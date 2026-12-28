# RaceItUp development

## 0.9.7 release validation

The [release notes](Release-0.9.7.md) cover the five-wide start, computer drivers, Blender assets, cockpit and collision feedback, audio and local testing. The [60,000-race calibration](Computer-Race-Calibration.md) passed on all eight maps. The [earlier balance review](Computer-Race-Balance.md) applies to the staggered grid.

[RaceItUp 0.9.7](https://github.com/indipranisha/RaceItUp/releases/tag/v0.9.7) was tagged at desktop commit `735c57d` and [browser commit `80caf0e`](https://github.com/indipranisha/raceitup-browser/tree/v0.9.7).

- [Fresh installs and reinstalls](https://github.com/indipranisha/RaceItUp/actions/runs/52303615390), [staged upgrades](https://github.com/indipranisha/RaceItUp/actions/runs/52304351678) and [public-feed upgrades](https://github.com/indipranisha/RaceItUp/actions/runs/52305506008) passed on Windows x64, Linux x86-64 and Intel macOS. The upgrade tests started on 0.9.6.
- All 416 game resources matched across the three desktop packages. Anonymous downloads of all six GitHub assets matched the release files. The signed manifest passed 36 updater checks.
- The source ZIP passed installation, reinstallation, 3,620 simulation checks, 351 competition checks, 140 seeded drives, save retries, Nitrox input and audio shutdown. The installed Mac game passed the race walkthrough, five camera views, course rendering, driving and damage checks.
- Apple silicon and Rosetta both passed staged upgrades. A disposable 0.9.6 Mac installation detected the public update, cleared a cancelled download, retried, relaunched and preserved scores, stamps, settings, custom artwork and cars. Switching profiles and reopening the game preserved the test data.
- The [published website](https://github.com/indipranisha/RaceItUp/actions/runs/52305504482) passed download and layout checks at 380 and 1,366 pixels. The public browser files matched the build. A live computer race rendered all five cameras in Chrome without console errors.
- A [subsequent browser deployment](https://github.com/indipranisha/raceitup-browser/commit/5362168e4d2ae2ab17c399b429073e9702016819) kept version 0.9.7 and split the initial download from the car and course packs. The live files matched all eight manifest hashes. A second Chrome race passed in all five views without console errors.
- The Mac application has an ad hoc signature without Apple notarization. Windows Setup has no publisher signature. The calibration measures a simulated driver at full speed. Human validation remains open.

## 0.9.6 release validation

[RaceItUp 0.9.6](https://github.com/indipranisha/RaceItUp/releases/tag/v0.9.6) ships Race Against Computer on eight maps. The desktop tag points to `86b5dd9`. The [browser tag](https://github.com/indipranisha/raceitup-browser/tree/v0.9.6) points to `cff7e54`. The website now includes the World Tour outer ring and four new screenshots.

- [Fresh installations](https://github.com/indipranisha/RaceItUp/actions/runs/52258225629), [staged 0.9.5 upgrades](https://github.com/indipranisha/RaceItUp/actions/runs/52258869667) and [public-feed 0.9.5 upgrades](https://github.com/indipranisha/RaceItUp/actions/runs/52260524713) passed on Windows x64, Linux x86-64 and Intel macOS.
- All 406 game resources matched across desktop packages. All six files downloaded from GitHub matched their release originals. The updater passed 36 checks. A disposable Apple silicon installation detected the public release, removed a cancelled download, retried, relaunched and preserved the test driver's scores, stamps, car artwork and settings.
- The source ZIP passed installation and reinstallation, 3,610 simulation checks, 196 computer-race checks, 140 endurance drives and audio shutdown. The browser game files matched the local export and the public game ran in all five camera views. The site fit 380 and 1,366 pixel widths without horizontal scrolling.
- [Difficulty measurements](Computer-Race-Implementation.md) cover 2,400 synthetic starts. Starting fifth remains harder. Larger samples and human playtesting remain outstanding.
- The update manifest is signed. The macOS package uses an ad hoc signature without Apple notarization. Windows Setup has no publisher signature.

## 0.9.5 release validation

[RaceItUp 0.9.5](https://github.com/indipranisha/RaceItUp/releases/tag/v0.9.5) is available for macOS, Windows and Linux. The desktop [Home](home-095.jpg) and [About](about-095.jpg) screens and the transparent startup image show `V 0.9.5` below the U. The browser build uses the same splash.

The five original scans were smoothed in Blender and retain their original texture masks. The [Scala](renault-scala-rear.jpg) and [Creta](creta-ii-bodywork.jpg) use revised shoulder contours, sills and physical door pulls. The [GT](gt-lighting.jpg) has curved lamp housings and a tapered wing. The [Formula car](formula-wings.jpg) has new aerodynamic surfaces, mirrors and helmet. These are game interpretations. Some scan edges around the windows and arches remain uneven up close.

The showroom and Balanced or High races render the seated pilot and seats behind tinted glass. Low uses the cheaper projected cabin on closed cars. Formula keeps its helmet on every preset. Traffic uses the simpler single-pass body. The [vehicle matrix](../tests/vehicle_matrix.gd) checks that the glass pass shares the live artwork texture, stays off the bonnet camera and can be disabled when Auto drops to Low.

- Local simulation passed 3,610 checks. Branding passed on 18 player and traffic variants. Save retry and the World Tour checks passed.
- A disposable Mac export passed 135 night combinations covering nine models, three tyre sizes and five cameras, with one graphics preset per tyre size. Garage identity, damage, respawn, save and drive, logo placement, camera cycling and profile reload also passed.
- Short World Tour samples with Nitrox on an Apple M3 Max used a 1920 × 1080 window. Across the five views, 95th percentile frame times were 2.08–3.03 ms on Low and 3.33–4.24 ms on High. Low scales the internal 3D resolution. Physical lower-end PCs still need testing.
- Windows Setup passed archive and payload verification. All 396 game resources matched between the Windows, Linux and macOS exports. All six public release files matched local copies. The update manifest signature and all package checksums passed.
- [Fresh installs](https://github.com/indipranisha/RaceItUp/actions/runs/52238754791), [staged upgrades](https://github.com/indipranisha/RaceItUp/actions/runs/52239415776) and [public updater checks](https://github.com/indipranisha/RaceItUp/actions/runs/52246402711) passed on Windows x64, Linux x86_64 and Intel macOS. Each upgrade started with 0.9.4. Windows and Linux used software rendering.
- Apple Silicon and Rosetta both passed staged upgrades. A separate 0.9.4 Mac installation showed the update dot automatically, removed a cancelled partial download, retried and restarted. Scores, stamps, car, logo, vinyl and settings survived switching profiles and reloading. A simulated hour on an M3 Max covered 216,000 ticks, 3,600 sampled frames and five day transitions. Two real-time FMOD runs passed with 20 tracks each.
- The [browser build](https://github.com/indipranisha/raceitup-browser/tree/v0.9.5) was built locally from the tagged source. The public game files matched the build. A cold load logged a WebAssembly wait, then completed all five camera views. The repeat drive finished without console errors or warnings. The [website](https://raceitup.prateekdubey.in/) passed layout checks at 380 and 1366 pixels with the updated gallery and camera previews.
- The Mac build is ad hoc signed and lacks Apple notarization. The Windows installer has no publisher signature. These are independent of the signed in-app update manifest.

## 0.9.4 release validation

[RaceItUp 0.9.4](https://github.com/indipranisha/RaceItUp/releases/tag/v0.9.4) is available for macOS, Windows and Linux. All six public files matched the local packages, signed manifest, source archive and checksums.

- [Fresh installs](https://github.com/indipranisha/RaceItUp/actions/runs/52151583626) passed on Windows x64, Linux x86_64 and Intel macOS. Each ran 3,610 simulation checks, 140 seeded drives and save retry checks. The [Windows installer test](../tests/windows_installer.ps1) locked the executable, an FMOD library, the uninstaller and the Start menu shortcut in separate attempts. The previous files, registration and profile survived, and reinstall and uninstall passed.
- [Staged upgrades](https://github.com/indipranisha/RaceItUp/actions/runs/52152181214) and [public-feed upgrades](https://github.com/indipranisha/RaceItUp/actions/runs/52153463690) exercised 0.9.3 to 0.9.4 on all three systems. Windows and Linux also tested FMOD, garage identity, damage, shield rendering, an accelerated hour of driving and 70 course and camera combinations.
- An isolated Mac running 0.9.3 detected the update automatically. Cancelling a partial download removed it. Retrying installed and restarted the game. Scores, stamps, settings, team name, uploaded logo and vinyl survived the upgrade and a driver switch. Apple Silicon and Rosetta both passed the staged upgrade.
- All 385 game resources matched across the three desktop packages. A Mac with an M3 Max passed 70 course and camera samples, 135 night combinations, bonnet impact, shield rendering and the Creta horn test. For native FMOD tests use real time. Running the mixer suite with accelerated fixed frames caused channel reuse errors. Two real-time runs passed all 20 tracks.
- The [browser version](https://raceitup.prateekdubey.in/run/) passed five-view Chrome checks. The live build includes the [version label follow-up](https://github.com/indipranisha/raceitup-browser/commit/a76bd07d90a7cbbcae36fb50a478c72434e3e229) after the browser tag. The public deployment matched its build manifest. The download page passed checks at 380 and 1,366 pixels wide.

The [desktop version label](https://github.com/indipranisha/RaceItUp/commit/4546117417d900f156f3848ff18deb74807318d0) landed after the desktop release tag. The downloadable desktop packages match the tag.

The updater manifest is signed. The Mac app uses an ad hoc signature without Apple notarization. Windows has no publisher signature. Hosted software rendering does not establish physical low-end PC frame rates or speaker quality.

## 0.9.3 release validation

[RaceItUp 0.9.3](https://github.com/indipranisha/RaceItUp/releases/tag/v0.9.3) shipped for macOS, Windows and Linux on 27 December 2026. The [browser edition](https://github.com/indipranisha/raceitup-browser/tree/v0.9.3) is available at [Play in Browser](https://raceitup.prateekdubey.in/run/). All six public release downloads matched the local release files.

| Milestone | Changes |
| --- | --- |
| 0.9.0 | Far Chase in regular and random drives, new camera preview, revised Blender bodies for the Creta II and Scala, cockpit details, steering damping, glass, body wear, tyre flex and exhaust visuals |
| 0.9.1 | Four scenic passes and a minimap challenge on World Tour, regional ambience blending, tunnel sound balance, water and road highlights, snow shoulders, mist and sugar surface changes |
| 0.9.2 | Less work behind the car between mirror refreshes, fewer Balanced motion blur samples, an adaptive resolution fallback in Auto and longer benchmark options |
| 0.9.3 | Shared desktop and browser collision, braking and shield logic, profile and camera regression tests, fixed channel-count assumptions and a desktop resource comparison in the packaging script |

### Local verification

| Check | Result |
| --- | --- |
| Simulation | Both source trees passed 3,571 checks and 140 seeded drives each with Godot 4.4.1. Each passed World Tour checks including assisted crossings from both directions. |
| Packages | The macOS ZIP, Windows installer and Linux archive passed extraction checks. All 385 packed game resources matched across the three targets. The Windows executable extracted from the installer matched the staging copy. |
| Installed Mac | Clean install, reinstall and a disposable 0.8.10 to 0.9.3 replacement passed the save probe. All five camera positions cycled correctly. Far Chase survived profile reload. Signed feed validation passed 36 checks using a published feed. |
| Native graphics | Apple M3 Max passed 70 course and view samples and 135 night combinations. Damage, bonnet contact, shield rendering, the garage, collectibles and horn selection passed. |
| Audio | FMOD passed checks for 27 engine layers, all 20 existing music tracks, two ambience channels, pause and shutdown. The Godot fallback passed the engine tests in both source trees. |
| Extended drive | Car World on Low ran 216,000 accelerated ticks with 3,600 sampled frames, five day wraps and 445 contacts. The pre-release Mac World Tour benchmark with Nitrox measured 120 seconds across five views at 1920 × 1080 on Low. The engine reported 8.33 ms at the 95th percentile for each view. The benchmark excludes the HUD and audio mix. |
| One-hour drive | The packaged Apple Silicon build ran continuously for 3,604 seconds on an M3 Max at 960 × 540 on Low with a 30 fps cap, the mirror enabled and sound muted. Automated driving in Car World reached 270 km/h across five views. The test recorded 216,001 ticks, 108,084 frames and 446 contacts with no detected failures. |
| Browser | Chrome loaded the exported Web build, opened the album and trophy, drove on Sunny Coast and switched through all five cameras with no console errors. The six browser manifest hashes and compressed copies matched. |
| Website | Seven generator tests passed. The live site passed Chrome checks at 380 and 1,366 pixels wide. The mobile preview switched to the daytime Far Chase image. |

### Platform verification

[Fresh installations](https://github.com/indipranisha/RaceItUp/actions/runs/52093016127), [staged upgrades](https://github.com/indipranisha/RaceItUp/actions/runs/52091633334) and [public-feed upgrades](https://github.com/indipranisha/RaceItUp/actions/runs/52093951017) passed on Windows x64, Linux x86_64 and Intel macOS. A local Apple Silicon source build also passed installation and reinstall tests. The Windows and Linux runners used software rendering and passed all 70 course and camera checks.

The public updater detected 0.9.3 automatically on disposable Mac installations of 0.8.10 and 0.8.11. Cancelling a partial download removed it. Retrying installed the signed-manifest release and restarted the app. Scores, stamps, driver settings, car names, uploaded logos and vinyl survived the upgrade.

The updater manifest is signed. The Mac app uses an ad hoc signature without Apple notarization. The Windows installer has no publisher signature. Physical low-end PC performance and speaker output remain unverified.

## Previous releases

## RaceItUp 0.8.5

[Fresh install and reinstall](https://github.com/indipranisha/RaceItUp/actions/runs/51999193951) and [staged 0.8.4 upgrades](https://github.com/indipranisha/RaceItUp/actions/runs/51999957185) passed on Windows x64, Linux x86_64 and macOS. The Windows Basic Render Driver and Linux llvmpipe runners each passed the damage HUD, all 56 camera checks, 216,000 ticks with 120 sampled frames and the FMOD channel checks. These hosted machines lack physical audio outputs. Their render times do not predict frame rates on a physical PC. The release packages contained 299 identical game resource files across platforms.

On Apple M3 Max, a separate 120-second Low run at 1280 × 720 used forced offscreen draws with the HUD, mirror and FMOD active. The 95th-percentile frame took 7.49 ms. The mirror averaged 19.8 updates per second. Sampled resident memory ranged from 895 to 905 MiB after the first ten seconds.

The Apple Silicon build passed 2,658 simulation checks, 140 seeded traffic drives, 56 course and camera checks and the staged upgrade from 0.8.4. The [long drive](../tests/long_drive.gd) ran 216,000 simulation ticks with 3,600 sampled Low frames, including five day wraps, 358 contacts, mirror, map and FMOD. It did not measure an uninterrupted hour of real-time frame pacing. Physical lower-end GPU testing, Windows publisher signing and Apple notarization remain open.

Short 1080p Low measurements on Apple M3 Max across all four views ranged from 65.3 to 104.2 fps on Candy Circuit and 109.9 to 120.0 fps on Car World. Mirror updates ranged from 19.3 to 20.3 per second. Each three-second sample excluded sound and HUD. These figures apply only to the test Mac.

Candy Circuit and Car World each have an original 19-second loop edited from OpenAI Sound ambience. Both use the effects volume. [Audio shutdown](../tests/audio_shutdown.gd) exercises the engine fallback. [Native audio](../tests/native_audio.gd) checks the FMOD route changes and pause levels. Traffic takes the speed of a slowing lead car into account and can abandon the return leg of a weave. A simultaneous scrape cannot hide a head-on collision. Traffic and steering advance only to the instant the car reaches the finish line.

The [contact simulation](../game/src/run.gd) distinguishes glancing contact, bumper impacts and head-on collisions at the first swept pose. A bump interrupts clean distance and cannot earn near-miss points. A zero-health impact uses the existing recovery and protection timers. The [damage display test](../tests/damage_display.gd) runs from a disposable desktop installation with `--disable-render-loop --fixed-fps 60` and `RACEITUP_QA_HOME` set to the isolated home. It compares the same frame with and without the spark effect, checks all four camera modes, and verifies Low graphics, Reduced motion, repair and health restoration.

The [two updated Blender models](../scripts/blender/touring.py) use fitted trim, separate lens surfaces, curved glass, wheel arch liners and preprocessed levels of detail. The [Creta II](creta-garage.png) and [Scala](scala-garage.png) use the existing garage slots and part painting. The five horn samples and a short scrape are edited OpenAI Sound effects. Creta Signature recreates a twin-tone horn. It is the default when selecting the Creta body shape. Saved horn choices remain editable. The [FMOD test](../tests/native_audio.gd) checks each horn, the scrape and the bumper impact as separate channels. The [Creta horn test](../tests/creta_horn.gd) starts with a saved Coach horn, selects Creta Signature, tests the garage preview and verifies the same FMOD sound plays when pressing H after saving.

The [HUD map](creta-map.png) uses the road curve and live traffic positions from the simulation. It shows the finish only in races. World Tour keeps its own two-loop map. The display test checks the rendered arrow at the car’s position in every camera view.

## RaceItUp 0.8.4

The game opens with a transparent RaceItUp splash. Car World joins the campaign as the seventh course, with new scenery on the original five. The [scope 1.3 review and map gallery](SCOPE-1.3-AUDIT.md) covers migration rules, tests and remaining work. [Desktop checks](https://github.com/indipranisha/RaceItUp/actions/workflows/desktop.yml) cover source installs and published upgrades.

## RaceItUp 0.8.3

At Full speed, the five tiers reach 90, 120, 150, 180 and 210 km/h. Holding Shift with W or Up adds up to 60 km/h at each tier’s top speed. [The cockpit](level-5-nitrox.png) and dashboard have a 300 km/h scale. Previously unrestricted profiles keep full speed. Custom limits still apply during boost.

The [simulation tests](../tests/simulation.gd) exercise the normal and boosted speeds on all six courses in each tier, braking, lane changes and collisions at up to 270 km/h. [World Tour checks](../tests/world_checks.gd) cover all five tiers and saved settings. [Desktop installation tests](../.github/workflows/desktop.yml) check that the upgraded game preserves scores, cars, progress and options, then reaches 270 km/h in sixth gear.

## Earlier release 0.8.2

The [Candy Circuit renderer](../game/src/candy.gd) shares the road surface, vegetation and night lighting with the other circuits. It adds detailed coiled sweets, glass pavilions, flowering verges and a moving observation wheel. Compare [day](candy-circuit.png) and [night](candy-circuit-night.png).

All five top speeds rose 25%. The packaged Mac game reached 131.25 km/h on Level 5 and 196.875 km/h with Nitrox in sixth gear. The [cockpit](candy-boost.png) rounds that to 197 km/h. Both instruments use a 200 km/h scale.

Local checks passed on Apple M3 Max with Godot 4.4.1, including 1,844 simulation assertions, 120 seeded drives, the profile migration checks, 24 updater checks, graphical verification, packaged driving and FMOD playback tests. The short 1080p Candy Circuit benchmark averaged 118–120 fps on High and 116–120 fps on Low across four camera views. Use the [benchmark](../tests/benchmark.gd) with `-- --candy --preset=3` or `-- --candy --preset=1` to repeat it. The [desktop workflow](https://github.com/indipranisha/RaceItUp/actions/workflows/desktop.yml) checks the released installers and upgrades on Windows and Linux, including four camera views on Sunny Coast and Candy Circuit. These checks do not measure performance on consumer graphics hardware.

## Earlier release 0.8.1

The [fixed-tick simulation](../game/src/run.gd) owns gear, RPM, shift timing and stripe crossings. Upshifts occur at 19, 36, 54, 76 and 98 km/h. Downshifts occur 4 km/h below each threshold. A single gear state drives both displays and the motor pitch. The gearbox preserves the existing acceleration and top speed. The brief transmission and road sounds use the same effects mixer as the horn and brakes.

[Afterburn](../game/src/afterburn.gdshader) draws crossed additive sheets at the exhaust tips. The speed pass masks the cockpit gauges, foreground car and road centre. The circular repair graphic has been removed. The protection highlight cycles every four physics ticks and remains steady with Reduced motion. The number of visible pulses depends on display frame rate.

The local Mac build passed all 1,828 simulation checks and all 108 body, tyre and camera combinations. The graphics tests verify dial positions in the logical viewport, both grips, speed and gear text, and exhaust visibility by camera. Native FMOD tests checked the new effects on live channels alongside the existing 20 music tracks. The packaged drive test covered the bonnet impact and recovery. The Mac bundle passed strict local signature verification. The four driving effects load into the mixer’s bank and are released at shutdown. See [Desktop installation runs](https://github.com/indipranisha/RaceItUp/actions/workflows/desktop.yml) for hosted Windows, Linux and macOS installation tests and the Windows and Linux 0.7.0 upgrade checks.

## Earlier preview 0.8.0

The garage includes nine editable vehicles. [Blender source](../scripts/blender/specials.py) builds the four additions. The Scala and Creta shapes are game interpretations. The new Candy Circuit uses course ID 6 so World Tour retains ID 5. Existing campaign stamps keep their IDs and previously unlocked tiers stay open. Fresh saves require all six stamps per tier.

The [simulation](../tests/simulation.gd) passed 1,547 checks including steering release, lane assistance, old saves and player switching. The [endurance suite](../tests/endurance.gd) passed 120 drives covering all six courses and five tiers. The World Tour checks passed. All 108 combinations of body, tyre size and camera passed the night rendering test. The branding test checked 18 player and traffic configurations. All 28 updater checks passed with the signed 0.7.0 manifest.

The packaged Mac app passed the driving and FMOD checks on Apple M3 Max. The [player UI test](../tests/player_ui.gd) uses a fresh installation inside an isolated QA home. With `-- --live` the test reports version 0.6.3 and checks that the signed public offer triggers the green dot without opening Update. Without the flag it checks appearance and removal of the dot with test events. Both runs verified the first-use prompt, showroom drag, driver change, local rankings using simulated finish times and reload from disk. Neither test installs a release.

The macOS bundle passed strict local signature verification. Windows and Linux archives were checked on the build host. Native Windows and Linux runs and a published 0.8.0 upgrade remain unverified.

## Earlier release 0.7.0

The campaign now ends at the chequered line. The default lap is 2.00 km on each of the five maps at every difficulty. Settings also offers 1, 3 and 5 km. Race progress follows position, so reversing costs distance. The clock includes stops and repairs, freezes during pause and records a best finish for each distance. Stamps and older timed records are retained. Free Roam and the World Tour gate challenge keep their existing rules.

The new instruments use original dial artwork from [instruments.cjs](../scripts/instruments.cjs), backlit 3D pointers, simulated RPM and a speed scale covering the top boosted speed. The 20-track procedural score has a faster tempo and separate drum, bass, chord and lead voices. Five seconds of protection are indicated by a countdown and two gentle glints per second on the body, or a steady glow with Reduced motion.

The Blender pipeline welds scan seams before smoothing the sheet metal and filtering surface normals. It preserves the model triangle budgets, UV layouts and physical vehicle bounds. The paint shader suppresses scanned bumps on glass and painted areas and adds trim, grilles and shaped rear lamps. Some irregularities remain around small details such as mirrors.

Godot 4.4.1 passed 1,478 simulation checks, 100 seeded drives, the World Tour checks and 26 signed updater checks. Native Mac rendering covered 60 combinations of bodies, tyre sizes and views, plus ten branding cases. An isolated Mac install and reinstall retained its test profile. The [native test](../tests/native_audio.gd) checks rendered frames, real FMOD channels for all 20 tracks, motor pitch, mute, crossfade and shutdown. On the M3 Max the 1080p World Tour benchmark sampled 109–120 fps across the four views on Low and 115–120 fps on Auto at High. Each sample covers three seconds. Results on PCs will depend on the GPU and driver.

## Earlier builds

# RaceItUp 0.6.0 development report

World Tour is a road-based exploration mode with a continuous island, ten regions, ten connecting roads and two linked circuits. The geometry uses architectural miniatures and procedural terrain. Exploration stays on the road network. Freely traversable countryside and photographic detail remain outside this build.

[World checks](../tests/world_checks.gd) exercise all five new speed limits, the 1.5× boost, gate laps, shortcut steering, recovery, old speed preference migration and the ten-picture limit with all six optional designs. [Render checks](../tests/tour.gd) visit each district and switch through all four views. The simulation passed 1,094 checks, 100 seeded endurance drives and 22 update checks on the Mac development host.

At 1920×1080 on an Apple M3 Max the World Tour benchmark measured 109–119 fps across the four views on Low and 116–120 fps on Auto at High, sampling three seconds per view. These are short renderer samples. The 20 Hz Low mirror, mesh level of detail, shorter draw range and simpler distant wheels aim to reduce GPU load. Results on integrated Windows graphics are still unmeasured.

The 0.6.0 packaged Mac drive verified the FMOD engine channel, a 5.006 second card shuffle, a 73.5 km/h first-tier boost, a bonnet-view collision at 4.869 m and the four-second recovery. An isolated upgrade from the 0.5.2 Mac ZIP installed the signed update, relaunched and kept the test car, stamps, settings and score. The export also rendered all ten regions on Low with one uploaded picture and one optional poster, then restored both after reloading.

A clean source build on macOS exposed an inconsistent ad hoc signature for the FMOD framework. The setup and packaging scripts now verify the bundle. If necessary they re-seal only local ad hoc exports after checking the nested framework. The first headless import can emit `texture_2d_get` diagnostics from Godot's dummy graphics driver when saving GLB previews. Check the actual rendered assets with `--verify` and [the tour smoke test](../tests/tour.gd).

## Earlier release 0.5.0

This playable alpha continues [scope 1.3](../RaceItUp-Scope.md). The 0.5.0 build adds a saved artwork picker, built-in badge options, a wheel preview and last-drive figures. It tracks the two Shift keys independently, checks save bytes before rotating the backup and recovers interrupted writes. Route sections now cycle in groups with a different landmark order on later laps. Staggered traffic reserves more room for passing, especially near hill crests.

The [endurance suite](../tests/endurance.gd) passed 100 one-minute assisted drives across all five maps and difficulties, using four seeds per combination. It checks lane separation, signal intervals, section reuse in both directions, damaged saves and failed temporary writes. The [installation probe](../tests/install_probe.gd) retained a 0.4.2 test profile after a manual replacement with the 0.5.0 Mac app. The 1080p night benchmark on Apple M3 Max measured 119.0, 120.0, 120.0 and 119.5 fps in Chase, Cockpit, Bonnet and Bumper respectively on Auto with High selected. Mirror updates averaged 59.8–60.0 per second. See the benchmark conditions below.

## Earlier changes

Version 0.4.2 adds live Free Roam scores, a saved rearview mirror toggle, faster card shuffling with sound and traffic plates from 32 Indian cities. Choose **Update** on the home screen and confirm **Update & restart** to upgrade from 0.4.1. Existing profiles keep their cars, records and settings.

## Repository rename

Version 0.4.1 points the in-game updater, installation instructions and release links to [indipranisha/RaceItUp](https://github.com/indipranisha/RaceItUp). Install it over 0.4.0 with **Update** on the home screen. The installation directory and saved data format are unchanged.

## Updates and trackside posters

The [public repository](https://github.com/indipranisha/RaceItUp) contains the game, assets, installers’ source and release tools. The [release page](https://github.com/indipranisha/RaceItUp/releases/latest) hosts binaries. The home screen checks a signed update description, offers a download with confirmation and restarts at Home. Profile files now live inside the installation. The previous Godot save and backup are migration inputs only.

![Update available in a simulated older client](update-available.png)

![Confirm version and size before downloading](update-confirm.png)

Before 0.6.0, five brands appeared on double-sided hoardings and posters on all routes. These local designs include the supplied portrait on Progressive Prateek and LinkedIn panels.

## Fixed branding

The supplied Progressive Prateek emblem is now part of the front, rear and steering wheel. All five player bodies retain the fixed **CITZ. OF INDIA** rear plate. Traffic cars display the same random six-digit number and Indian city on both ends. The editable badge and team name now use the side windows. Existing saves retain their artwork and names. The [branding test](../tests/branding.gd) checks the logo, player inscription, traffic plates and mounting height with personal artwork present.

![Pickup with the fixed emblem and rear plate](bumper.png)

## Random Free Roam

**Random Free Roam** draws from all five saved garage slots and the four cameras in scope 1.3. A car preview and a camera example [shuffle independently](shuffle.png) for five seconds with a short paper sound on each change. The two cards then lock, slide together and start the run. The camera examples are game captures from Sunny Coast. The ride itself uses the selected car's saved styling, a random route, the current tier and a random tick of the ten-minute sky cycle. Reduced motion slows the shuffle and removes card wobble. Escape, Back or switching away during the draw cancels it.

Free Roam shows points, near misses and peak speed in the upper right. One forward metre earns one point and each near miss adds 50. The personal best is saved with the other Free Roam records. Press M during a drive or use the pause menu to toggle the rearview mirror. Hiding it also stops the rear camera from rendering.

Free Roam records use the body that was actually driven. The original car slot, view and world clock survive a random drive. The normal Race and Free Roam flows still use the saved clock and camera.

![The selected pair in the Mac build](random-free-roam.png)

## Bonnet collision

The old fixed contact threshold could let long vehicles overlap before impact. The renderer could also draw ahead of the checked simulation position. The old protection behaviour allowed passage through a vehicle. The exact original play session had no recorded inputs, so the tests cover each of those cases.

- The [contact calculation](../game/src/vehicle_spec.gd) uses length and width for both models. The simulation sweeps relative motion along four oriented axes over each 60 Hz tick and stops all vehicles at first contact. Rendering interpolates between checked positions. Camera selection is independent of collision handling.
- The first two seconds cover repair and lane clearance. Two more seconds count down to Go. During the five protected seconds, conflicting traffic moves out of the way without adding another impact.
- The Bonnet view uses the car's painted surface. The minibus shows a short front sill. The bumper camera stays within the body length.

![The yellow pickup stops against an approaching SUV](bonnet-impact.png)

## Art and rendering

All five cars use textured meshes from [Mint](https://mint.gg/free-realistic-3d-car-models). The minibus uses a passenger minivan. Paint, glass tint, lamps, badges and vinyl use a custom shader. The player's wheels rotate and steer with individual damped vertical movement. Garage clicks trace the actual mesh. The cockpit adds leather grain, stitching, stalks, wipers and wood trim on selected models. The road mixes worn and clean asphalt with wear in the tyre tracks. Rock formations, shrubs, wall lanterns and benches supplement the route scenery. See the [asset register](../game/assets/Scenery.txt).

![Orchard Hills at night in the cockpit test](orchard-night.png)

## Rendering baseline on Apple M3 Max (0.3.0)

The [render benchmark](../tests/benchmark.gd) requested 1920 × 1080 on macOS with the Godot 4.4.1 OpenGL compatibility renderer. It drove Rainbow Town at night with Level 5 traffic, headlights, mirror and protection, using seed 123. Each camera had a one-second warmup and three measured seconds. The test excludes menus, audio and race HUD. It measures rendered frames. Physical input latency and minimum hardware remain unmeasured.

| Quality | Chase fps | Cockpit fps | Bonnet fps | Bumper fps | Mirror updates/s |
| --- | ---: | ---: | ---: | ---: | ---: |
| Auto selected High | 120.4 | 119.3 | 120.0 | 120.0 | 59.8–60.2 |
| Balanced | 120.0 | 119.9 | 120.0 | 120.0 | 29.9–30.0 |
| Low | 120.1 | 118.6 | 120.0 | 120.0 | 19.9–20.3 |

High frame times at the 95th percentile ranged from 8.33 to 8.57 ms. Auto downshifts after sustained slow frames. Low and Reduced motion disable radial motion blur. The operating system chooses the GPU.

## Verification

- [Simulation](../tests/simulation.gd) passed 1,094 checks. It covers all 25 map clears, a simulated hour of Free Roam with 205 impacts, day cycle boundaries, assists, save recovery, music bags, Nitrox and records. The collision cases include all 25 body pairs in four views with oncoming, following and reverse approaches, a crossing within one tick, a sideswipe and a protected encounter.
- [Night rendering](../tests/vehicle_matrix.gd) passed 60 body, tyre and camera combinations. It checked saved paint and tint, door selection, camera layers, steering and braking lights, and produced a frame for each combination. This automated check cannot certify visual quality at every angle.
- The graphical verification covered route changes, four cameras, reduced motion, quality switching, keyboard and simulated touch input, garage editing, badge generation, import and save reload. It accelerates the race clock for results.
- In 0.3.1 the [packaged Mac test](../tests/drive_smoke.gd) used an isolated profile. Cards locked at 5.009 seconds on Hatchback and Cockpit, with Orchard Hills at dusk. The test verified the selected drive and advancing clock. In a separate boosted Bonnet run a pickup stopped against an oncoming SUV at 4.868 m between centres. One crash started a 240-tick recovery followed by protected driving. In 0.3.0 the [throttle test](../tests/package_smoke.gd) measured 35 km/h and 42 km/h with Shift and W.
- The macOS app has a verified local ad hoc signature. Archive checks cover the Mac ZIP, Linux tarball and Windows NSIS package, including a byte comparison of the Windows payload against the export. The [Windows and Linux jobs](https://github.com/indipranisha/RaceItUp/actions/runs/51838431408) passed native source builds, installation, save persistence through reinstall, headless driving, simulation, endurance and updater tests. Windows also exercised a failed install with a locked executable, checked the shortcut and removed the program while keeping the profile. The Mac source installation and reinstall passed locally using a disposable home folder and cached, checksum-verified archives.
- In the 0.5.0 Mac export, the shuffle settled at 5.000 seconds. The boosted Bonnet test registered one collision at 4.868 m between vehicle centres, recovered and resumed with protection. A separate hour of simulated play across all five maps with one rendered frame per second of simulation recorded 175 recoveries and 59–61 MB of static memory across map boundaries. This sampled run does not measure an hour of continuous rendering.

![Pickup on Pine Valley](pine-valley.png)
