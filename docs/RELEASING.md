# RaceItUp release guide

RaceItUp checks the latest stable GitHub release for a small signed file named `RaceItUp-update.json`. The [updater](../game/src/updater.gd) only accepts a numeric, newer major.minor.patch version and the filename compiled for the current OS. It downloads that version's asset only after confirmation. The signed description supplies its expected length and SHA-256. The embedded public key verifies the signature. A changed package or description fails validation.

## Mac updater verification

The macOS build scripts use Xcode Command Line Tools to compile **RaceItUp Update Agent** for Intel and Apple Silicon. They embed it in `RaceItUp.app/Contents/Helpers` before signing the outer bundle. The helper uses the system libcurl library directly for HTTPS transfers and never launches the command-line client. The editor and exports without the helper use Godot’s HTTP client. Both paths verify the feed signature and the package digest before installation. For a manual Mac export, run `bash scripts/macos/embed_update_agent.sh path/to/RaceItUp.app` before `scripts/verify_mac_bundle.sh`.

Run the signed manifest test below on a Mac to exercise native completion, failure, progress and cancellation. Also test a disposable installed build with the public feed. Verify the green dot before opening Update, cancel a partial download, retry it and confirm that the replacement launches with the same save. Test a copy installed directly in a writable Applications folder as well as the standard RaceItUp folder. Never point an upgrade test at a player's live installation.

## Startup and graphics checks

Desktop setup and packaging regenerate the transparent splash before import. The splash, Home and About show the project version beneath the U, for example `V 0.10.3`. For manual exports, regenerate the splash after a version change and commit the updated `game/assets/boot.png` with the version bump.

After changing the [brand kit](../branding/README.md), run the pinned Godot editor with `--headless --path game --script ../scripts/boot_logo.gd` to sync the icon, wordmark and splash. Reimport with `--headless --path game --import` before export. Verify that the first window shows the centered RaceItUp title on transparency where the compositor supports it, and that the menu and game are opaque afterward. The installed probe checks the packaged PNG and its alpha channel. The desktop upgrade workflow renders all eight courses on Windows and Linux. Run `tests/courses.gd` with `--fixed-fps 60 --disable-render-loop` on a Mac with a display as well.

## Cross-platform checks

The desktop packaging script calls [package_parity.py](../tests/package_parity.py) on the temporary stage. This verifies the internal Godot pack checksums, compares resource hashes across all three targets and requires the fifth camera preview. Run the installer and upgrade workflows separately to verify operating system integration.

For a paced graphics test on a machine with a display, run the following command from the repository root with Godot 4.4.1 on PATH. The test spreads the requested measurement time across the five views. Each view also gets a one-second warmup. The accelerated long drive exercises gameplay and FMOD separately.

```sh
godot --path game --script ../tests/benchmark.gd -- --seconds=3600 --preset=1 --tour --nitrox
```

Add `--720p` for 1280 × 720 and `--lights-off` for a second pass without headlights. Record the actual display size, graphics adapter, frame times and mirror cadence. Repeat on target hardware before claiming minimum specifications.

For a continuous one-hour drive, run the **Continuous rendered drive** workflow or use a disposable checkout and QA account. Set `RACEITUP_QA_HOME` to a temporary directory containing `qa-home` and run `godot --path game --script ../tests/realtime_drive.gd -- --seconds=3600 --width=1280`. Keep the render loop enabled. The test cycles cameras, reverses, repairs, measures joins and reports memory and frame timing each minute. Hosted software rendering does not establish physical device performance or speaker quality.

## Prepare a release

1. Update the version together in game/project.godot, game/export_presets.cfg, scripts/windows.nsi and the README. Use a fresh version for each release.
2. On macOS run `./scripts/setup.sh test`, `./scripts/setup.sh verify` and `./scripts/setup.sh build` to provision the pinned Godot editor and export templates. Setup also fetches the checksum-pinned FMOD bindings and runtime. Confirm distribution coverage for each release and keep the library files beside the executable on Windows and Linux. Install NSIS 3 and 7-Zip on the build host. Make sure makensis and 7zz are on PATH.
3. Run `./scripts/package_desktop.sh`. Use a fresh output directory. The packaging script exports from isolated staging folders, keeps local saves out of the downloads, verifies the Mac signature and checks the Windows payload when 7zz is present.
4. Commit the reviewed source. Create the source archive, sign the manifest and check the results using the commands below. Only a release maintainer with the matching private key can sign official updates. Keep that file outside the checkout and back it up privately. The default signing location is `~/.config/raceitup/release.pem`. Set `RACEITUP_SIGNING_KEY` to use another secure location. Only the public key is included in the repository.
5. Test the three installers on their respective platforms. Use a disposable writable installation for upgrade tests. Keep ordinary players' saves out of the tests.

```sh
version=0.10.3
out="dist/$version"
git archive --format=zip --prefix=RaceItUp/ -o "$out/RaceItUp-Source.zip" HEAD
python3 scripts/sign_update.py "$out" "$version"
.tools/Godot.app/Contents/MacOS/Godot --headless --path game --script ../tests/update_checks.gd -- "$PWD/$out/RaceItUp-update.json"
(cd "$out" && shasum -a 256 RaceItUp-* >SHA256SUMS && shasum -a 256 -c SHA256SUMS)
```

## Publish on GitHub

Use tag `vMAJOR.MINOR.PATCH` matching the signed version. Upload the three platform packages, source ZIP, signed description and SHA256SUMS to the same draft. Publish as a stable latest release when the asset list is complete. Test an anonymous download and compare all digests. The signing key is separate from both Apple Developer ID and Windows publisher signing.

For a staged upgrade test, publish the signed assets as a prerelease and run the Desktop installation workflow at the candidate tag with the previous version as input. Windows, Linux and Intel Mac runners install that version, verify the candidate manifest, download the published package and check replacement, relaunch, saved data, top speed and mixer shutdown. Windows and Linux also check camera rendering and FMOD playback. Run those checks on a Mac with a display using a disposable installation under an isolated QA home. Promote the release to latest and repeat against the public feed.

## Installation behaviour

- Before updating, the game saves the current profile. The download goes under the installation's Data/Update folder. Failure to save prevents installation.
- On Mac and Linux, a helper rechecks the archive digest, extracts to a temporary sibling, verifies the candidate and waits for the running game to close. It swaps the bundle or executable and launches the replacement. A failed swap restores the previous program. Startup failures after the OS accepts a launch require manual recovery.
- The Windows NSIS package waits for the game process, replaces the game and registers the new version before relaunching. A failed file replacement attempts rollback. The installer uses the normal per-user target. Its executable can remain in Data/Update until a later launch.
- Keep Data intact for manual repairs. For recovery, close the game, back up Data, then reinstall a known good package. If the signing key is lost, the existing client cannot authenticate releases under another key. Distribute a new trusted installer before using a replacement key.
