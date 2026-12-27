"""Check Godot 4.4 desktop exports in the trusted local staging directory."""
import hashlib
import struct
import sys
from pathlib import Path


def resources(path):
    data = path.read_bytes()
    # Format 2 starts with GDPC, the pack version and engine major/minor.
    # Embedded packs carry offsets relative to the start of the pack.
    start = data.index(struct.pack("<4I", 0x43504447, 2, 4, 4))
    base = start + struct.unpack_from("<Q", data, start + 24)[0]
    entries, = struct.unpack_from("<I", data, start + 96)
    cursor = start + 100
    hashes = {}
    for _ in range(entries):
        length, = struct.unpack_from("<I", data, cursor)
        cursor += 4
        name = data[cursor:cursor + length].rstrip(b"\0").decode()
        cursor += length
        offset, size, checksum, flags = struct.unpack_from("<QQ16sI", data, cursor)
        cursor += 36
        payload = memoryview(data)[base + offset:base + offset + size]
        if flags or len(payload) != size or name in hashes:
            raise ValueError(f"Unexpected entry in {path} for {name}")
        if hashlib.md5(payload).digest() != checksum:
            raise ValueError(f"Damaged resource in {path} for {name}")
        hashes[name] = hashlib.sha256(payload).digest()
    for required in ("src/run.gdc", "src/main.gdc", "src/tour.gdc", "assets/camera4.jpg.import"):
        if required not in hashes:
            raise ValueError(f"Missing {required} in {path}")
    return hashes


def verify(stage):
    expected = resources(stage / "mac/RaceItUp/RaceItUp.app/Contents/Resources/RaceItUp.pck")
    for filename in ("dist/windows/RaceItUp.exe", "linux/RaceItUp/RaceItUp.x86_64"):
        actual = resources(stage / filename)
        differences = [name for name in expected.keys() | actual.keys()
                       if expected.get(name) != actual.get(name)]
        if differences:
            raise ValueError(f"Resources differ in {filename} for {sorted(differences)}")
    print(f"All {len(expected)} game resources match across macOS, Windows and Linux")


if __name__ == "__main__":
    verify(Path(sys.argv[1]))
