## What's new

- All nine cars have distinct recorded engines. The GT uses an AC Cobra 427 and the Formula car uses a Red Bull Renault V8. The Scala uses a Renault 19 recording and the Creta II uses a diesel donor.
- Engine pitch follows RPM over a narrower range. Mechanical sounds ease off at the speed limit and return as Nitrox builds.
- The automatic gearbox now adapts to your speed limit. With a 90 km/h cap, it shifts into sixth at 72 km/h and settles at 3,000 RPM at 90 km/h.

See the [recording credits](https://github.com/indipranisha/RaceItUp/blob/v0.10.2/game/assets/Engine-Recordings.txt) for all nine sources and donor vehicles.

## Installation

Back up the Data folder before upgrading a desktop installation. Keep the folder when replacing the game.

- Windows x64 uses RaceItUp-Setup.exe. The installer has no publisher signature.
- On macOS, extract RaceItUp-macOS.zip and move the RaceItUp folder into your home Applications folder. The app is ad hoc signed and has no Apple notarization.
- On Linux x86_64, extract RaceItUp-Linux-x86_64.tar.gz under your home directory. Keep the libraries beside the game.

Verify downloads against SHA256SUMS. The in-game updater verifies the signed manifest before installing. To update the browser game, reload the game page without clearing site data.

## Rebuilding the sounds

Run `python3 scripts/render_engines.py` with NumPy to rebuild the 27 loops from the short source clips in `art/engines`. Only the finished WAVs and credits ship with the game. File names, two-second loop lengths and 24 kHz mono imports stay the same.
