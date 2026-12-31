"""Exercise the actual GitHub installer and upgrade in a clean hosted VM."""
import hashlib
import json
import os
from pathlib import Path
import subprocess
import sys
import time

if os.getenv("RUNNER_ENVIRONMENT") != "github-hosted" or os.getenv("GITHUB_ACTIONS") != "true":
    raise SystemExit("Use a fresh GitHub-hosted runner")
windows = sys.platform == "win32"
mac = sys.platform == "darwin"
tmp = Path(os.environ["RUNNER_TEMP"]).resolve()
folder = (Path(os.environ["LOCALAPPDATA"]) / "Programs" if windows else tmp) / "RaceItUp"
exe = folder / ("RaceItUp.exe" if windows else "RaceItUp.x86_64")
asset = "RaceItUp-Setup.exe" if windows else "RaceItUp-Linux-x86_64.tar.gz"
if mac:
    bundle = folder / "RaceItUp.app"
    exe = bundle / "Contents/MacOS/RaceItUp"
    asset = "RaceItUp-macOS.zip"
# Godot stores the game outside the engine binary on macOS.
payload = bundle / "Contents/Resources/RaceItUp.pck" if mac else exe
data = folder / "Data"
if folder.exists():
    raise SystemExit("Expected a clean installation")
os.environ["RACEITUP_TEST_DATA"] = str(data)
previous = os.environ["PREVIOUS"]
target = os.environ["CANDIDATE"]
tests = Path(__file__).resolve().parent


def fetch_assets(version, dest, *names):
    command = ["gh", "release", "download", "v" + version, "-D", dest, "--clobber"]
    for name in names:
        command.extend(["-p", name])
    for attempt in range(3):
        try:
            subprocess.run(command, check=True, timeout=120)
            return
        except (subprocess.CalledProcessError, subprocess.TimeoutExpired):
            if attempt == 2:
                raise
            time.sleep(3 * (attempt + 1))


def download(version, label):
    dest = tmp / label
    fetch_assets(version, dest, asset, "RaceItUp-update.json", "SHA256SUMS")
    sums = {n: h for h, n in (line.split() for line in (dest / "SHA256SUMS").read_text().splitlines())}
    for name in (asset, "RaceItUp-update.json"):
        if hashlib.sha256((dest / name).read_bytes()).hexdigest() != sums[name]:
            raise SystemExit("Checksum mismatch " + name)
    return dest


def probe(script, *args):
    log = tmp / (script + ".log")
    flags = [] if script == "native_audio" else ["--headless"]
    graphics = {"damage_display", "long_drive", "garage_identity", "respawn_display"}
    if script == "courses" or script in graphics:
        flags = ["--disable-render-loop", "--fixed-fps", "60"]
    if script in graphics:
        # Hosted desktops have no speaker endpoint. Route only Godot's
        # system output to Dummy. FMOD still runs and native_audio keeps
        # the default driver for its independent channel checks.
        flags += ["--audio-driver", "Dummy"]
    cmd = [exe, *flags, "--verbose", "--log-file", log,
           "--script", tests / (script + ".gd"), "--", *args]
    result = subprocess.run(cmd, timeout=480 if script in {"courses", "long_drive"} else 240, stdout=subprocess.DEVNULL, stderr=subprocess.STDOUT)
    text = log.read_text(errors="replace") if log.exists() else ""
    if result.returncode or "SCRIPT ERROR" in text:
        print(text[-2500:])
        raise SystemExit(f"{script} failed with {result.returncode}")
    if script == "audio_shutdown" and ("Audio shutdown passed" not in text or "leaked at exit" in text or "Leaked instance:" in text):
        print(text[-2500:])
        raise SystemExit("Audio shutdown check failed")
    if script == "courses":
        if ("Course frames 70, failures 0" not in text or "SHADER ERROR" in text):
            print(text[-2500:])
            raise SystemExit("Course rendering failed")
        print("All seven courses passed 70 camera checks")
    if script in graphics:
        summary = {"damage_display": "Damage display", "long_drive": "Long drive",
                   "garage_identity": "Garage identity failures 0",
                   "respawn_display": "Respawn graphics failures 0"}[script]
        lines = [line for line in text.splitlines() if summary in line]
        # Keep adapter, audio and OS startup diagnostics visible even when
        # they occur well before the last 2500 characters of verbose logs.
        diagnostics = [line for line in text.splitlines() if "ERROR:" in line or "FAIL " in line]
        for line in diagnostics[:15]:
            print(script, line, flush=True)
        if not lines or diagnostics or "leaked at exit" in text:
            print(text[-2500:])
            raise SystemExit(f"{script} did not complete cleanly")
        print(lines[-1])
    if script == "native_audio":
        print(*[line for line in text.splitlines() if "Native " in line])
        if (text.count("Native views 5 on") != 2 or "route Candy Circuit" not in text or "route Car World" not in text
                or "Native mixer FMOD tracks 20 failures 0" not in text
                or "SHADER ERROR" in text or "ObjectDB instances leaked" in text):
            print(text[-2500:])
            raise SystemExit("Native renderer or mixer failed")
    if script == "release_update":
        print(*[line for line in text.splitlines() if "Updater " in line])
    print(script, "passed", flush=True)


old=download(previous, "old")
os.environ.pop("GH_TOKEN",None)
candidate=Path("packages").resolve()
sums={n:h for h,n in (line.split() for line in (candidate/"unsigned.sha256").read_text().splitlines())}
for name,h in sums.items():
    assert hashlib.sha256((candidate/name).read_bytes()).hexdigest()==h
def install(directory):
    if windows:
        subprocess.run([directory / asset,"/S"],check=True,timeout=120)
    elif mac:
        subprocess.run(["ditto","-x","-k",directory / asset,tmp],check=True)
        subprocess.run(["codesign","--verify","--deep","--strict",bundle],check=True)
        subprocess.run(["lipo",exe,"-verify_arch","arm64","x86_64"],check=True)
    else:
        subprocess.run(["tar","-xzf",directory / asset,"-C",tmp],check=True)
install(old)
probe("install_probe","--first")
before=hashlib.sha256(payload.read_bytes()).digest()
install(candidate)
assert hashlib.sha256(payload.read_bytes()).digest()!=before
probe("install_probe")
print("Preserved the 0.10.4 test profile and confirmed version",target,flush=True)
for suite in ["engine_audio","contact_audio"]:
    text=subprocess.check_output([exe,"--audio-driver","Dummy","--disable-render-loop","--script",tests/(suite+".gd")],stderr=subprocess.STDOUT,timeout=120,text=True)
    print(text[-800:], flush=True)
    assert "FMOD" in text and "SCRIPT ERROR" not in text and ("layers=27 failures=0" in text or "Contact audio FMOD failures 0" in text)
if not mac:
    probe("native_audio","--park")
    probe("respawn_display")
    probe("damage_display")
    probe("courses","--sample-frames")
    probe("long_drive","--sparse")
for i in range(3): probe("audio_shutdown")
print("PASS manual install over",previous,"to",target,"with packaged audio and saved progress")
