## What's new

- When a profile is damaged, RaceItUp rebuilds it from the last valid backup and keeps both the backup and damaged file. If repair fails, the recovered profile opens read-only.
- Older profiles with a missing unlock level can resume. Migration also checks interrupted saves.
- When another copy has changed the save on disk, the game warns you before it can overwrite the newer progress. Close the older copy and reopen the game.

## Installation

Back up the Data folder before upgrading a desktop installation. Keep the folder when replacing the game.

- Windows x64 uses RaceItUp-Setup.exe. The installer has no publisher signature.
- On macOS, extract RaceItUp-macOS.zip and move the RaceItUp folder into your home Applications folder. The app is ad hoc signed and has no Apple notarization.
- On Linux x86_64, extract RaceItUp-Linux-x86_64.tar.gz under your home directory. Keep the libraries beside the game.

Verify downloads against SHA256SUMS. The in-game updater verifies the signed manifest before installing. To update the browser game, reload the game page without clearing site data.
