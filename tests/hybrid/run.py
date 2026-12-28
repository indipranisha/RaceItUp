"""Run the RaceItUp competition balance schedule with shared GPU decisions."""
import argparse
import asyncio
import json
import math
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import time

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
SOURCES = ("competition", "cpu_driver", "handling", "pickups", "run", "tour", "vehicle_spec")
HEADLESS = ["--headless"]
PROJECT = """config_version=5
[application]
config/name="RaceItUpBalanceQA"
run/flush_stdout_on_print=true
[threading]
worker_pool/max_threads=2
[display]
window/size/viewport_width=180
window/size/viewport_height=110
[rendering]
renderer/rendering_method="mobile"
"""


def editor(requested):
    if requested:
        return Path(shutil.which(requested) or requested).resolve(strict=True)
    binary = {"darwin": "Godot.app/Contents/MacOS/Godot",
              "win32": "Godot_v4.4.1-stable_win64_console.exe"}.get(
                  sys.platform, "Godot_v4.4.1-stable_linux.x86_64")
    local = ROOT / ".tools" / binary
    if local.is_file():
        return local
    for name in ("godot4", "godot"):
        if shutil.which(name):
            return Path(shutil.which(name))
    raise ValueError("Point --godot at the Godot 4.4.1 editor")


def snapshot(out):
    """Freeze the same small, asset-free physics project for every process."""
    project = out / "cpu"
    src = project / "src"
    src.mkdir(parents=True)
    (project / "project.godot").write_text(PROJECT)
    (project / ".godot").mkdir()
    (project / ".godot/global_script_class_cache.cfg").write_text("list=[]\n")
    for name in SOURCES:
        shutil.copyfile(ROOT / f"game/src/{name}.gd", src / f"{name}.gd")
    # The balance script only uses DEFAULTS. Avoid pulling UI, car assets,
    # extensions or the real profile into this project.
    profile = (ROOT / "game/src/profile.gd").read_text(encoding="utf8")
    defaults = next((s for s in profile.splitlines() if s.startswith("const DEFAULTS ")), "")
    if not defaults.endswith("}"):
        raise ValueError("Review the changed Profile.DEFAULTS before running balance tests")
    (src / "profile.gd").write_text(
        'extends RefCounted\nconst Run=preload("run.gd")\n' + defaults + '\n', encoding="utf8")
    shutil.copyfile(HERE.parent / "competition_report.py", project / "competition_report.py")
    # Expose the original, synchronous trial loop to a persistent worker.
    # Only the two process-lifecycle statements are different in the copy.
    body = (HERE.parent / "competition_balance.gd").read_text(encoding="utf8").rstrip()
    entry = "func _initialize():\n\tvar args=OS.get_cmdline_user_args()"
    if body.count(entry) != 1 or not body.endswith("\n\tquit()"):
        raise ValueError("Review the changed competition_balance.gd entry point")
    body = body.replace(entry, "func run_batch(args):").removesuffix("\n\tquit()")
    (project / "competition_balance.gd").write_text(body + "\n", encoding="utf8")
    for file in ("tables.gd", "worker.gd"):
        shutil.copyfile(HERE / file, project / file)
    return project


def instrument(cpu):
    """Swap only the two factory dependencies in a private copy."""
    project = cpu.with_name("hybrid")
    shutil.copytree(cpu, project)
    for script, original, replacement in [("run", "handling", "road"),
                                          ("competition", "cpu_driver", "driver")]:
        path = project / f"src/{script}.gd"
        body = path.read_text(encoding="utf8")
        old = f'preload("{original}.gd")'
        if body.count(old) != 1:
            raise ValueError(f"Unexpected {original} preload in {script}.gd")
        path.write_text(body.replace(old, f'preload("res://{replacement}.gd")'), encoding="utf8")
    for pattern in ("*.gd", "*.glsl"):
        for file in HERE.glob(pattern):
            shutil.copyfile(file, project / file.name)
    return project


def environment(log):
    home = log.parent / ("qa-home-" + log.stem)
    home.mkdir()
    return dict(os.environ, HOME=str(home), CFFIXED_USER_HOME=str(home),
                RACEITUP_QA_HOME=str(home), XDG_DATA_HOME=str(home / "data"),
                XDG_CONFIG_HOME=str(home / "config"), XDG_CACHE_HOME=str(home / "cache"),
                APPDATA=str(home), LOCALAPPDATA=str(home))


def run_godot(exe, project, flags, script, log, timeout):
    env = environment(log)
    cmd = [str(exe), "--path", str(project), *flags, "--script", script]
    with log.open("wb") as output:
        result = subprocess.run(cmd, cwd=project, env=env, stdout=output, stderr=subprocess.STDOUT,
                                timeout=timeout)
    text = log.read_text(encoding="utf8", errors="replace")
    if result.returncode or any(x in text for x in ("ERROR:", "SCRIPT ERROR", "FAIL ")):
        raise RuntimeError(f"Godot failed ({result.returncode}), see {log}\n{text[-600:]}")
    return text


def prepare_gpu(exe, cpu, mode):
    if mode == "cpu":
        return None
    project = instrument(cpu)
    flags = ["--audio-driver", "Dummy", "--disable-render-loop", "--rendering-method", "mobile"]
    if sys.platform == "darwin":
        flags.extend(["--rendering-driver", "metal"])
    try:
        text = run_godot(exe, project, flags, "compute.gd", cpu.parent / "compute.log", 120)
        if "GPU_TABLES " not in text:
            raise RuntimeError("Missing GPU completion record")
    except (RuntimeError, subprocess.TimeoutExpired) as error:
        if mode == "gpu":
            raise
        print(f"GPU setup unavailable. Using CPU. {error}", file=sys.stderr, flush=True)
        return None
    # Never silently continue after a numerical or verification failure.
    checked = run_godot(exe, project, HEADLESS, "verify.gd", cpu.parent / "verify.log", 120)
    if "VERIFIED " not in checked:
        raise RuntimeError("GPU results were not verified")
    for line in (text + "\n" + checked).splitlines():
        if line.startswith(("DEVICE ", "GPU_TABLES ", "VERIFIED ")):
            print(line, flush=True)
    return project


def shard_count(starts, workers, batch):
    # Each index covers all three difficulties. Odd strides mix the eight maps.
    count = max(math.ceil(starts / batch), workers * 4)
    return min(starts, count | 1)


def read_rows(text, shard, stride, args):
    """Require exactly one ordered triple for every assigned schedule index."""
    lines = [line for line in text.splitlines() if line.startswith("TRIAL,")]
    assigned = range(shard, 8 * args.samples, stride)
    if len(lines) != 3 * len(assigned):
        raise ValueError(f"Wrong trial count for shard {shard}")
    for i, idx in enumerate(assigned):
        route, trial = idx % 8, idx // 8
        seed = None
        for level in range(3):
            line = lines[3*i+level]
            row = list(map(int, line.split(",")[1:]))
            expected = [route, level, (trial//5+route) % 5, (trial+route*2) % 9,
                        (trial+trial//4+route) % 4 + 1]
            if (len(row) != 14 or row[:5] != expected or row[11:13] != [args.cap, int(args.throttle)]
                    or not 1 <= row[6] <= 4 or row[7] <= 0 or not 1 <= row[8] <= 4
                    or (seed is not None and row[5] != seed)):
                raise ValueError(f"Invalid trial for index {idx}: {line}")
            seed = row[5]
            yield 3*idx+level, line


async def read_batch(proc, log, token):
    lines = []
    while True:
        raw = await proc.stdout.readline()
        if not raw:
            raise RuntimeError(f"Worker stopped before batch {token}, see {log.name}")
        log.write(raw)
        line = raw.decode("utf8", errors="replace").strip()
        if "ERROR:" in line or "FAIL " in line:
            raise RuntimeError(f"{line} in {log.name}")
        if line.startswith("COMPLETE "):
            if line != "COMPLETE " + token:
                raise ValueError(f"Unexpected batch completion {line} in {log.name}")
            return "\n".join(lines)
        lines.append(line)


async def run_schedule(exe, project, args):
    start = time.monotonic()
    log_dir = project.parent / (project.name + "-logs")
    log_dir.mkdir()
    count = shard_count(8 * args.samples, args.workers, args.batch)
    workers = min(args.workers, count)
    # next() is called on one event loop, with no await between claim and send.
    pending = iter(range(count))
    rows = [None] * (24 * args.samples)
    hits = [0, 0]
    done = 0
    last = start

    async def worker(number):
        nonlocal done, last
        path = log_dir / f"{number:03}.log"
        params = [0, count, args.samples, args.seed, args.cap,
                  "throttle" if args.throttle else "normal", project.name]
        proc = await asyncio.create_subprocess_exec(
            str(exe), "--path", str(project), "--headless", "--script", "worker.gd",
            "--", *map(str, params), cwd=project, env=environment(path),
            stdin=asyncio.subprocess.PIPE, stdout=asyncio.subprocess.PIPE,
            stderr=asyncio.subprocess.STDOUT)
        try:
            with path.open("wb", buffering=0) as log:
                for shard in pending:
                    token = f"{shard:010d}"
                    proc.stdin.write(token.encode("ascii"))
                    await proc.stdin.drain()
                    try:
                        text = await asyncio.wait_for(read_batch(proc, log, token), args.timeout)
                    except asyncio.TimeoutError as error:
                        raise RuntimeError(f"Batch {shard} timed out, see {path}") from error
                    for index, line in read_rows(text, shard, count, args):
                        if rows[index] is not None:
                            raise ValueError(f"Duplicate assignment {index}")
                        rows[index] = line
                        done += 1
                    now = time.monotonic()
                    if now-last >= 15 or done == len(rows):
                        print(f"{done}/{len(rows)} races, {done/(now-start):.2f} races/s", flush=True)
                        last = now
                proc.stdin.close()
                tail, _ = await asyncio.wait_for(proc.communicate(), 60)
                log.write(tail)
                if proc.returncode or b"ERROR:" in tail:
                    raise RuntimeError(f"Worker shutdown failed, see {path}")
                for line in tail.splitlines():
                    if line.startswith(b"HITS "):
                        _, road, ai = line.split()
                        hits[0] += int(road)
                        hits[1] += int(ai)
        finally:
            if proc.returncode is None:
                try:
                    proc.kill()
                except ProcessLookupError:
                    pass
                await proc.communicate()

    print(f"{project.name}: {workers} workers, {count} queued batches, {len(rows)} races",
          flush=True)
    tasks = [asyncio.create_task(worker(i)) for i in range(workers)]
    try:
        await asyncio.gather(*tasks)
    finally:
        for task in tasks:
            task.cancel()
        await asyncio.gather(*tasks, return_exceptions=True)
    if done != len(rows):
        raise ValueError("Incomplete schedule")
    if project.name == "hybrid" and not all(hits):
        raise ValueError("GPU rules were not exercised")
    (project.parent / (project.name + ".log")).write_text("\n".join(rows) + "\n")
    return rows, time.monotonic() - start, hits


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--godot", help="Path to Godot 4.4.1 (default: local .tools or PATH)")
    parser.add_argument("--mode", choices=("auto", "gpu", "cpu"), default="auto",
                        help="Auto permits CPU fallback. GPU requires hardware compute.")
    parser.add_argument("--samples", type=int, required=True, help="Starts per map and difficulty")
    parser.add_argument("--seed", type=int, default=6194000, help="Offset passed to competition_balance")
    parser.add_argument("--cap", type=int, choices=[35, 45, 55, 65, 75, 90, 105, 120, 300], default=300)
    parser.add_argument("--throttle", action="store_true", help="Use throttle-only reference inputs")
    parser.add_argument("--workers", type=int, default=max(1, (os.cpu_count() or 1)-3))
    parser.add_argument("--batch", type=int, default=12, help="Maximum starts per batch (3 races each)")
    parser.add_argument("--timeout", type=int, default=900, help="Maximum seconds per batch")
    parser.add_argument("--compare", action="store_true", help="Replay the schedule on CPU for exact parity")
    parser.add_argument("--strict", action="store_true", help="Require the full competition report thresholds")
    parser.add_argument("--output", type=Path, help="New output directory, never reused")
    args = parser.parse_args()
    if min(args.workers, args.batch, args.samples, args.timeout) < 1:
        parser.error("Workers, batch size, samples and timeout must be positive")
    if args.compare and args.mode == "cpu":
        parser.error("--compare requires the GPU")
    if args.strict and (args.samples < 2500 or args.cap != 300 or args.throttle):
        parser.error("--strict requires >=2500 samples, full speed and reference inputs")
    exe = editor(args.godot)
    if args.output:
        out = args.output.resolve()
        out.mkdir(parents=True, exist_ok=False)
    else:
        base = ROOT / ".tools" / "hybrid"
        base.mkdir(parents=True, exist_ok=True)
        out = Path(tempfile.mkdtemp(dir=base))
    print("Run directory", out, flush=True)
    (out / "options.json").write_text(json.dumps(vars(args), default=str, indent=2))
    cpu = snapshot(out)
    start = time.monotonic()
    project = prepare_gpu(exe, cpu, "gpu" if args.compare else args.mode) or cpu
    setup = time.monotonic()-start
    rows, seconds, hits = asyncio.run(run_schedule(exe, project, args))
    timings = {"mode": project.name, "races": len(rows), "setup_s": setup, "races_s": seconds,
               "road_hits": hits[0], "ai_hits": hits[1]}
    if args.compare:
        baseline, cpu_seconds, _ = asyncio.run(run_schedule(exe, cpu, args))
        for idx, (measured, expected) in enumerate(zip(rows, baseline)):
            if measured != expected:
                raise ValueError(f"CPU disagreement at trial {idx}\n{measured}\n{expected}")
        timings["cpu_s"] = cpu_seconds
        timings["speedup_including_setup"] = cpu_seconds/(setup+seconds)
        print(f"Exact CPU match for all {len(rows)} trials", flush=True)
    print(json.dumps(timings, indent=2), flush=True)
    (out / "timings.json").write_text(json.dumps(timings, indent=2))
    cmd = [sys.executable, str(cpu / "competition_report.py"), str(out / (project.name + ".log"))]
    if args.strict:
        cmd.append("--strict")
    # Save the report as UTF-8 even on hosts with a legacy console encoding.
    with (out / "report.md").open("wb") as report:
        status = subprocess.run(cmd, stdout=report, env=dict(os.environ, PYTHONIOENCODING="utf-8"))
    print("Report", out / "report.md")
    return status.returncode


if __name__ == "__main__":
    try:
        sys.exit(main())
    except (OSError, ValueError, RuntimeError, asyncio.TimeoutError, subprocess.TimeoutExpired) as exc:
        sys.exit(str(exc))
