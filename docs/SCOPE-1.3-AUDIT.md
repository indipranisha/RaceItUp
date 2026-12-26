# RaceItUp • scope 1.3 review

This review compares [RaceItUp 0.8.4](https://github.com/indipranisha/RaceItUp/releases/tag/v0.8.4) with the [original scope](../RaceItUp-Scope.md) and later design decisions.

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
- The four specified views are Chase, Cockpit, Bonnet and Bumper. World Tour remains a separate exploration mode. Free Roam, including the random draw, can use any of the seven courses. The seven stamps in each of the five tiers give 35 clears.
- The standard lap is 2 km. The available distances are 1, 2, 3 and 5 km. Elapsed time still decides best finishes. The original timed completion rules and example times no longer apply.
- The five normal caps are 90, 120, 150, 180 and 210 km/h. Holding Shift and forward adds up to 60 km/h at the cap over 1.5 seconds. A depleted tank refills in 20 seconds of eligible driving. Custom speed limits still apply.
- The permanent logo and rear inscription remain fixed. Custom badges and stickers are additional artwork. Recovery takes two seconds of repairs and a two-second countdown, followed by five protected seconds. Reduced motion makes the protection effect steady.

### Save compatibility

The [profile migration](../game/src/profile.gd) keeps the highest tier each driver could previously enter. It never awards a Car World stamp retroactively. A driver who has already opened Level 3 can replay Car World in Levels 1 and 2 or continue at Level 3. New unlocks require all seven courses. The Champion display requires all 35 stamps.

Old course stamps retain IDs 0–24 and Candy Circuit retains 25–29. Car World adds 30–34. World Tour keeps its earlier route ID and cannot award a campaign stamp. Back up your Data folder if you may return to 0.8.3. That older version will reject profiles containing stamps above 29.

## Work still open

| Priority | Scope checks | Evidence and next step |
| --- | --- | --- |
| High | P01, P06, P07 • first drive | The [HUD](../game/src/main.gd) shows short text hints for four seconds. Add the staged picture cues and one retry for missed actions. Some garage and settings controls are smaller than the proposed 64 logical pixels. Verify keyboard focus, pointer and touch targets on real hardware, then run supervised child playtests. |
| High | P03, P05, P08, V03–V05 • road safety and fair finishes | [Swept contacts](../game/src/run.gd) take priority before awarding a finish. The draft requests a finish on a simultaneous impact. Define the exact tie and add a test for the last tick. Check crest visibility and reachable escape lanes at 270 km/h and at recovery. Seeded traffic tests cannot prove every manoeuvre avoidable. |
| High | P04, P09, R09 • sustained play | Run an uninterrupted hour with rendering, sound and mirror on each target OS. Test night visibility, the ten-minute wrap, frame pacing, steering latency and asset reuse in both directions. Agree a minimum PC and verify 30 fps there, 60 fps on the reference desktop and at least 15 mirror updates per second. |
| High | V07–V09, R08 • distribution and recovery | Test fresh installation, offline Windows setup, signed updates, rollback after a late failure, storage exhaustion and uninstall retention for the seven-course build. Repeat with a copy of an older multi-player profile. Windows publisher signing and Apple Developer ID signing and notarization remain open. |
| Medium | R01–R04 • vehicle art and garage | The [glass shader](../game/src/vehicle.gdshader) approximates the cabin and [cockpits](../game/src/cabin.gd) share parts. Refine model-specific interiors, wheel contact, paint masks, trim, shadows and sticker clipping. Add a tray for unmatched vinyl when changing body, with a preview before reassignment. Inspect all nine bodies and three tyre sizes, including traffic and the mirror. |
| Medium | R05, V10 • badges and artwork | The [local generator](../game/src/badges.gd) creates four outlines using preset motifs. Broader artwork generation, screening and the optional remote service flow are absent. Retain local generation and direct access. Recheck malformed images, cancellation, local privacy and recovery from write failure. |
| Medium | P04, R09 • environment detail | Large scenery groups still repeat on a 560 m cycle. Add longer landmark sequences, richer textures and modelled interiors behind prominent shop windows. Review the lake approaches, snow gallery and coaster from both travel directions for clipping, distant objects popping in, and abrupt lighting changes. |
| Medium | R06, R07 • sound | The [20-track CC0 synthesizer](../game/src/sound.gd) and FMOD mixer are present. Check long-session repetition, sound levels on small speakers and vehicle-specific timbre. Car World currently uses the town ambience and Candy Circuit uses the meadow. Give both their own sound beds. |
| Medium | V01–V06, R08 • input and records | Retest both physical Shift keys with mixed steering and focus changes across all platforms. Check near-miss distances, assist categories, tie handling, reset and backup restoration on older real-world saves. Confirm the results screen is understandable before the next drive. |

## Verification on this checkout

- [Simulation](../tests/simulation.gd) passed 2,252 checks including all 35 campaign finishes, repeated clears, saved stamps, two-player migration and separate Free Roam scoring. The simulated hour excludes graphics and audio.
- [Endurance](../tests/endurance.gd) passed 140 seeded traffic drives across all seven courses and five tiers. [World Tour and poster checks](../tests/world_checks.gd) and 24 [updater unit checks](../tests/update_checks.gd) also passed.
- [Graphical checks](../tests/courses.gd) cover all seven circuits and four cameras by day on High and by night on Low with Reduced motion. The coaster test samples one full 15-second circuit at 60 steps per second. Run with a real renderer using Godot 4.4.1 and the arguments `--fixed-fps 60 --disable-render-loop --path game --script ../tests/courses.gd`.
- [Benchmark](../tests/benchmark.gd) runs use a one-second warm-up and three measured seconds per view at 1920 × 1080. These short local checks exclude menus, sound and HUD. They do not certify minimum hardware or replace platform testing.
- Two test drivers earned separate Car World stamps, ranked correctly on the local Global board and retained both records after restart. Use the optional `-- --park` argument with [player UI](../tests/player_ui.gd) in a fresh isolated QA home. [Native FMOD](../tests/native_audio.gd) with the same argument passed four views each on Car World and Candy Circuit, 20 music tracks, driving sounds and shutdown. [World Tour](../tests/tour.gd) passed the graphical region and camera checks.
- Tested on Apple M3 Max with Godot 4.4.1. During development the short Car World runs averaged 115.0–120.1 fps on High and 119.4–120.0 fps on Low across four views. The mirror averaged 59.5–59.9 and 20.0 fps respectively. These samples precede the final scenery polish.
- The local universal Mac preview passed archive integrity, ad hoc signature verification, a fresh extraction and reinstallation with retained test data on Apple Silicon. The installed game reached 270 km/h, passed all 56 camera cases and ran the native FMOD tests. The export tool generated the missing FMOD framework metadata. For published package results see the [desktop upgrade tests](https://github.com/indipranisha/RaceItUp/actions/workflows/desktop.yml).
