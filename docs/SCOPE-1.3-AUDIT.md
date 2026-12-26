# RaceItUp • scope 1.3 review

This review compares [RaceItUp 0.8.5](https://github.com/indipranisha/RaceItUp/releases/tag/v0.8.5) with the [original scope](../RaceItUp-Scope.md) and later design decisions.

## Current priorities

This list supersedes the pending work in the [1.3 draft](../RaceItUp-Scope.md). Five items are high priority and two are medium priority. Completed work stays in the table for traceability. The three dropped improvements are outside the release criteria. Existing features stay available.

### High priority

| Work | Current evidence | What to verify before closing |
| --- | --- | --- |
| Windows and Linux testing of the combined damage build | The [desktop workflow](https://github.com/indipranisha/RaceItUp/actions/workflows/desktop.yml) tests native installs and upgrades. The [upgrade test](../tests/release_check.py) now includes rendered damage and an accelerated hour on Windows and Linux. | On both operating systems, run fresh install and upgrade with disposable saves, then verify the [health meter and sparks](../tests/damage_display.gd), HUD map, [Creta horn](../tests/creta_horn.gd), repair, protection, update recovery and retained scores. Include offline Windows setup. Record native results separately from package checks. |
| Extended gameplay and lower-end GPU performance | The [accelerated hour](../tests/long_drive.gd) includes sampled frames, the mirror, HUD and FMOD. The [short benchmark](../tests/benchmark.gd) excludes the race HUD and audio. Low settings on an M3 Max do not establish performance on a lower-end PC. | Run an uninterrupted hour per target OS with traffic, HUD, sound and mirror enabled. Record hardware, resolution, preset, frame times, mirror rate, memory growth and steering response through day and night. Check 30 fps on a named lower-end PC, 60 fps on the reference desktop and at least 15 mirror updates per second. |
| Traffic avoidance and high-speed collisions | [Seeded drives](../tests/endurance.gd) cover assisted driving and lane spacing. [Simulation](../tests/simulation.gd) covers swept impacts and near passes. | At up to 270 km/h, check oncoming and weaving traffic, crest visibility, reachable escape lanes and clear respawns. Verify side damage, head-on impacts and adjacent-lane near misses in every view. In 0.8.5, an exact finish tie goes to the driver. The simulation tests impacts before and after the line and simultaneous contact at full boost. |
| Apple notarization and Windows publisher signing | The Mac package has an ad hoc signature. The [update manifest](RELEASING.md) has a separate signature. | Sign the Mac app with Developer ID, notarize, staple and verify a fresh download. Sign and timestamp the Windows game and installer, then verify the expected publisher on a clean PC. |
| Dedicated ambient audio for Candy Circuit and Car World | Implemented in 0.8.5. The [mixer](../game/src/sound.gd) selects separate 19-second chime and coaster loops. | FMOD and fallback checks cover route changes. Recheck the balance against the horn on physical speakers. |

### Medium priority

| Work | What to verify before closing |
| --- | --- |
| More realistic interiors, bodywork and surroundings | Refine model-specific cockpits, glass, trim, lighting, wheel contact, scenery detail and repetition. Inspect all nine bodies in the garage, on the road and in the mirror. Recheck frame times on lower-end hardware. |
| Fifth driving view | Four views are implemented. Choose the fifth camera position, then verify view cycling, saved preferences, Random Free Roam, HUD, mirror and respawn in all five views. |

### Dropped from scope

- Child-friendly visual tutorials and accessibility improvements. Keep existing hints, controls and Reduced motion.
- More advanced AI-generated logos. Keep the offline badge generator and image uploads.
- Improved vinyl placement and clipping. Keep the existing editor and saved decals.

## Damage meter and Mac update status

RaceItUp 0.8.5 combines the Mac updater fix with the damage system and live map. The public 0.8.4 download used the original collision rules.

| Area | Verified on Apple Silicon |
| --- | --- |
| Contact and recovery | Side brushes reduce health while the car keeps moving. A direct head-on empties the meter. Repairs start at zero, health returns for the countdown and the shield lasts five seconds. |
| HUD and effects | The [live map](creta-map.png) tracks your lane, bends, traffic and the race finish. The percentage shows remaining health. For one second a small number by the heart shows the last loss. Reduced motion keeps the percentage and suppresses sparks and the temporary number. |
| Release contents | The [installation probe](../tests/install_probe.gd) rejects the updater-only build at the replacement step. The combined app passed it and retained saved data. Two live release checks and a cancelled download passed. |
| Garage and sound | The rebuilt Creta II and Scala, five horn sounds and scrape effect are included. The Creta Signature sound is a recreation. |

On Apple Silicon, 2,658 simulation checks, 140 seeded traffic drives, 36 updater checks, World Tour checks, a rendered scrape, Random Free Roam, a Bonnet camera crash and FMOD playback passed. The save and reinstall tests used disposable profiles. The tests below for earlier builds are historical.

## Courses

![Seven courses in the drive picker](seven-courses.png)

| Course | What to look for on the first drive |
| --- | --- |
| [Sunny Coast](coast-marina.jpg) | A striped lighthouse with a sweeping night light, shuttered huts, a palm-lined marina, timber piers, curved sails and rippling shallows. |
| [Orchard Hills](orchard-mill.jpg) | Apple rows, a working lattice windmill, farm silos, a timber crossing and flowering verges. |
| [Pine Valley](pine-bridge.jpg) | Denser hillside forest, an elevated fire lookout, a lakeside steel truss crossing, lodges and reflective guide posts. |
| [Rainbow Town](town-night.jpg) | Colourful shopfronts with awnings, layered high-rises, an illuminated clock tower, a tram stop and balloon gardens. Window lighting changes after sunset. |
| [Snowcap Pass](snow-gondola.jpg) | Chalet balconies, drifting snow along the verges, moving cable cars, snow banks and a covered gallery with warm lights. Low and Reduced motion disable falling snow. |
| Candy Circuit | The sixth course retains its confectionery park and observation wheel. |
| [Car World](car-world.jpg) | A tyre arch, numbered pit garages, covered grandstands, rotating GT and Formula exhibits, giant wheels and a [moving car coaster](car-world-coaster.jpg). The rides are scenery. Reduced motion holds them still. |

The [route builder](../game/src/routes.gd) and [Car World rides](../game/src/park.gd) use Godot geometry, existing vehicle models and [registered textures](../game/assets/Scenery.txt). The landscapes remain stylised. Full photorealism needs further art work.

### Decisions that supersede the draft

- A player enters a local nickname. Personal and Global leaderboards cover one driver and all drivers on the same computer respectively. Neither requires a network account.
- The four current views are Chase, Cockpit, Bonnet and Bumper. A fifth is planned. World Tour remains a separate exploration mode. Free Roam, including the random draw, can use any of the seven courses. The seven stamps in each of the five tiers give 35 clears.
- The standard lap is 2 km. The available distances are 1, 2, 3 and 5 km. Elapsed time still decides best finishes. The original timed completion rules and example times no longer apply.
- The five normal caps are 90, 120, 150, 180 and 210 km/h. Holding Shift and forward adds up to 60 km/h at the cap over 1.5 seconds. A depleted tank refills in 20 seconds of eligible driving. Custom speed limits still apply.
- The permanent logo and rear inscription remain fixed. Custom badges and stickers are additional artwork. Recovery takes two seconds of repairs and a two-second countdown, followed by five protected seconds. Reduced motion makes the protection effect steady.

### Save compatibility

The [profile migration](../game/src/profile.gd) keeps the highest tier each driver could previously enter. It never awards a Car World stamp retroactively. A driver who has already opened Level 3 can replay Car World in Levels 1 and 2 or continue at Level 3. New unlocks require all seven courses. The Champion display requires all 35 stamps.

Old course stamps retain IDs 0–24 and Candy Circuit retains 25–29. Car World adds 30–34. World Tour keeps its earlier route ID and cannot award a campaign stamp. Back up your Data folder if you may return to 0.8.3. That older version will reject profiles containing stamps above 29.

## Earlier verification for 0.8.4

- [Simulation](../tests/simulation.gd) passed 2,252 checks including all 35 campaign finishes, repeated clears, saved stamps, two-player migration and separate Free Roam scoring. The simulated hour excludes graphics and audio.
- [Endurance](../tests/endurance.gd) passed 140 seeded traffic drives across all seven courses and five tiers. [World Tour and poster checks](../tests/world_checks.gd) and 24 [updater unit checks](../tests/update_checks.gd) also passed.
- [Graphical checks](../tests/courses.gd) cover all seven circuits and four cameras by day on High and by night on Low with Reduced motion. The coaster test samples one full 15-second circuit at 60 steps per second. Run with a real renderer using Godot 4.4.1 and the arguments `--fixed-fps 60 --disable-render-loop --path game --script ../tests/courses.gd`.
- [Benchmark](../tests/benchmark.gd) runs use a one-second warm-up and three measured seconds per view at 1920 × 1080. These short local checks exclude menus, sound and HUD. They do not certify minimum hardware or replace platform testing.
- Two test drivers earned separate Car World stamps, ranked correctly on the local Global board and retained both records after restart. Use the optional `-- --park` argument with [player UI](../tests/player_ui.gd) in a fresh isolated QA home. [Native FMOD](../tests/native_audio.gd) with the same argument passed four views each on Car World and Candy Circuit, 20 music tracks, driving sounds and shutdown. [World Tour](../tests/tour.gd) passed the graphical region and camera checks.
- Tested on Apple M3 Max with Godot 4.4.1. During development the short Car World runs averaged 115.0–120.1 fps on High and 119.4–120.0 fps on Low across four views. The mirror averaged 59.5–59.9 and 20.0 fps respectively. These samples precede the final scenery polish.
- The local universal Mac preview passed archive integrity, ad hoc signature verification, a fresh extraction and reinstallation with retained test data on Apple Silicon. The installed game reached 270 km/h, passed all 56 camera cases and ran the native FMOD tests. The export tool generated the missing FMOD framework metadata. For published package results see the [desktop upgrade tests](https://github.com/indipranisha/RaceItUp/actions/workflows/desktop.yml).
