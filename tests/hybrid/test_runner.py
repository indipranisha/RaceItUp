"""Quick scheduler tests. No renderer or running game is required."""
import argparse
import asyncio
import contextlib
from functools import partial
import io
from pathlib import Path
import sys
import tempfile
import unittest
from unittest.mock import patch

import run


def trials(idx):
    course, trial = idx % 8, idx // 8
    return "\n".join(
        f"TRIAL,{course},{level},{(trial//5+course)%5},{(trial+2*course)%9},"
        f"{(trial+trial//4+course)%4+1},{10000+idx},2,1000000,1,0,1000,300,0,0"
        for level in range(3)
    )


class SchedulerTests(unittest.TestCase):
    def setUp(self):
        self.args = argparse.Namespace(samples=1, workers=2, batch=1, seed=0, cap=300,
                                       throttle=False, timeout=5)
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.out = Path(tmp.name)

    def test_full_schedule(self):
        count = run.shard_count(20000, 11, 12)
        rows = set()
        for shard in range(count):
            ids = range(shard, 20000, count)
            self.assertLessEqual(len(ids), 12)
            rows.update(ids)
        self.assertEqual(rows, set(range(20000)))

    def test_out_of_order_merge(self):
        self.args.samples = 7
        received = []
        for shard in reversed(range(11)):
            text = "\n".join(trials(i) for i in range(shard, 56, 11))
            received.extend(run.read_rows(text, shard, 11, self.args))
        self.assertEqual([r[0] for r in sorted(received)], list(range(168)))

    def test_reject_bad_rows(self):
        lines = trials(0).splitlines()
        for bad in [lines[:-1], lines+[lines[0]], lines[::-1], [lines[1]]*3,
                    [lines[0].replace(",10000,", ",10001,")]+lines[1:],
                    [lines[0].replace(",300,", ",35,")]+lines[1:],
                    [lines[0].replace(",1000000,", ",0,")]+lines[1:]]:
            with self.subTest(bad=bad), self.assertRaises(ValueError):
                list(run.read_rows("\n".join(bad), 0, 8, self.args))

    def test_snapshot_isolation(self):
        cpu = run.snapshot(self.out)
        gpu = run.instrument(cpu)
        for module in run.SOURCES:
            file = Path(f"src/{module}.gd")
            self.assertEqual((run.ROOT/"game"/file).read_bytes(), (cpu/file).read_bytes())
            if module not in ("run", "competition"):
                self.assertEqual((cpu/file).read_bytes(), (gpu/file).read_bytes())
        with self.assertRaises(FileExistsError):
            run.snapshot(self.out)

    def test_failure_policy(self):
        cpu = run.snapshot(self.out)
        with patch.object(run, "instrument", return_value=self.out/"hybrid"), \
                patch.object(run, "run_godot") as launch, contextlib.redirect_stderr(io.StringIO()):
            self.assertIsNone(run.prepare_gpu("godot", cpu, "cpu"))
            launch.assert_not_called()
            launch.side_effect = RuntimeError("no adapter")
            self.assertIsNone(run.prepare_gpu("godot", cpu, "auto"))
            with self.assertRaises(RuntimeError):
                run.prepare_gpu("godot", cpu, "gpu")
            launch.side_effect = ["GPU_TABLES 460800 42336", RuntimeError("bad table")]
            with self.assertRaisesRegex(RuntimeError, "bad table"):
                run.prepare_gpu("godot", cpu, "auto")

    def test_process_pool(self):
        # Exercise the real pipes with a tiny worker. No seed is assigned twice.
        cpu = run.snapshot(self.out)
        script = cpu/"stub.py"
        script.write_text("""
import sys
args=sys.argv[sys.argv.index("--")+1:]
while True:
    token=sys.stdin.buffer.read(10)
    if not token: break
    i=int(token)
    for d in range(3):
        print(f"TRIAL,{i},{d},{i%5},{(2*i)%9},{i%4+1},{10000+i},2,1000000,1,0,1000,300,0,0")
    print("COMPLETE",token.decode(),flush=True)
""")
        launch = partial(asyncio.create_subprocess_exec, sys.executable)
        with contextlib.redirect_stdout(io.StringIO()), patch.object(asyncio, "create_subprocess_exec", launch):
            ordered, _, hits = asyncio.run(run.run_schedule(script, cpu, self.args))
        self.assertEqual("\n".join(ordered), "\n".join(trials(i) for i in range(8)))
        self.assertEqual(hits, [0, 0])

    def test_bad_worker_replies(self):
        for message in [b"SCRIPT ERROR: bad script", b"COMPLETE 0000000002", b""]:
            async def exercise():
                stream = asyncio.StreamReader()
                stream.feed_data(message)
                stream.feed_eof()
                proc = argparse.Namespace(stdout=stream)
                with (self.out/"bad.log").open("wb") as log:
                    await run.read_batch(proc, log, "0000000001")

            with self.subTest(message=message), self.assertRaises((ValueError, RuntimeError)):
                asyncio.run(exercise())


if __name__ == "__main__":
    unittest.main()
