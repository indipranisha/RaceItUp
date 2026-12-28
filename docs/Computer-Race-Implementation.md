# Race Against Computer

This page describes the published 0.9.6 grid. The [0.9.7 calibration](Computer-Race-Calibration.md) covers the side-by-side grid and the 60,000-race benchmark.

RaceItUp 0.9.6 adds a new single-player race. Choose **Drive → Race Against Computer**. The other Drive options are Solo Race, Free Roam, Random Free Roam and World Tour. The World Tour card still opens exploration. Choose World Tour inside race setup for a closed outer lap.

## Racing rules

- Four persistent drivers race the player on an otherwise closed course. All five use the selected speed level, maximum speed, handling, gear changes, grip, damage and Nitrox rules. Unlocks still govern the speed levels available in setup.
- Each race has a seeded field, grid, set of driving styles and pickup layout. A rematch reuses them. New Race rolls a fresh seed. The grid uses two cars, two cars and one car, with front bumpers at 0, −5.5 and −11 metres. Testing showed a rear-row disadvantage, so the game shortens the original 9-metre row spacing. Check the slot breakdown below before making further changes.
- The seven distance courses support 1, 2, 3 and 5 km. World Tour uses the 420 m outer radius and ten ordered gates. Its signed longitudinal station determines the angle. This prevents cutting onto a connector or gaining credit from reversing.
- Each car has an independent claim on the same map-specific pickups. Earn one point for each whole metre of progress and 100 per item. Finishing order depends solely on crossing time. Equal microsecond times share a place.
- The local profile stores attempts from Go, withdrawals, podiums, shared firsts and wins. The fastest time and highest place are tracked independently for the course, distance, difficulty, level, speed limit, assists and light setting. A write retry reuses the original result. The campaign and collection receive no credit from computer races.

## Runtime

The desktop and browser projects share the same race director, driver logic and race menu. The renderer still uses the game's regular graphics pipeline. Rival decisions and vehicle physics run locally on the CPU without a model, GPU inference, network requests or a separate AI engine.

- `game/src/competition.gd` owns five runs and ten car pairs. It advances a shared 60 Hz clock, sweeps relative movement, applies mass-dependent contact impulses and calculates front-bumper crossing fractions. Finished cars leave collision processing. Other drivers can continue while the player reads the results.
- `game/src/cpu_driver.gd` sends throttle, brake, steering and Nitrox requests. Each driver checks safety every tick and evaluates lane choices every fourth tick. Reaction delay, following distance, pace and missed opportunities vary by difficulty. Patient, Passer, Sprinter and Finisher use different tactics. No result is selected in advance.
- `game/src/run.gd` retains the same handling and tank rules. Recovery costs four seconds followed by five seconds of protection. A stationary car with a clear escape but no steering authority can use the same recovery.
- `game/src/race_menu.gd` handles setup, records and results. The player's traffic list holds render and audio snapshots of the other entrants. No ambient traffic is spawned in this mode.

## Repeating the checks

Use Godot 4.4.1 from the project root. The headless checks create a temporary player. Graphical tests require an isolated home named with `qa-home` and a matching `RACEITUP_QA_HOME`.

```sh
godot --headless --path game --script ../tests/competition.gd
```

For a reference run, use one process per shard with a separate Godot user directory. Each process takes a zero-based shard number, shard count, starts per map and difficulty, and seed offset. The following single-process run produces the same eight-map schedule as eight shards.

```sh
godot --headless --path game --script ../tests/competition_balance.gd -- 0 1 100 92000 > trial.log
python3 tests/competition_report.py trial.log
```

The synthetic player holds throttle after a seeded reaction delay, changes lanes when catching slower cars and uses timed Nitrox bursts. The schedule balances grid positions, cycles cars, lengths and levels and uses default assists. The report credits a shared win proportionally. Difficulty targets describe how often a reference driver beats all four rivals. Individual skill and starting position affect the outcome.

## Pre-release measurements


The final seeded run produced 323, 251 and 64 wins out of 800 starts at Low, Medium and High. All eight maps showed lower win rates as difficulty increased. The aggregate results were within two percentage points of 40%, 30% and 10%. High was on the lower boundary.

100 starts per map and difficulty, 2400 total. Percentages with approximate 95% intervals.

| Course | Low | Medium | High |
| --- | --- | --- | --- |
| Sunny Coast | 37.00% (28.2–46.8) | 28.00% (20.1–37.5) | 7.00% (3.4–13.7) |
| Orchard Hills | 39.00% (30.0–48.8) | 30.00% (21.9–39.6) | 7.00% (3.4–13.7) |
| Pine Valley | 41.00% (31.9–50.8) | 32.00% (23.7–41.7) | 7.00% (3.4–13.7) |
| Rainbow Town | 41.00% (31.9–50.8) | 36.00% (27.3–45.8) | 11.00% (6.3–18.6) |
| Snowcap Pass | 38.00% (29.1–47.8) | 32.00% (23.7–41.7) | 8.00% (4.1–15.0) |
| World Tour | 44.00% (34.7–53.8) | 34.00% (25.5–43.7) | 12.00% (7.0–19.8) |
| Candy Circuit | 44.00% (34.7–53.8) | 28.00% (20.1–37.5) | 9.00% (4.8–16.2) |
| Car World | 39.00% (30.0–48.8) | 31.00% (22.8–40.6) | 3.00% (1.0–8.5) |
| Overall | 40.38% (37.0–43.8) | 31.38% (28.3–34.7) | 8.00% (6.3–10.1) |

Rainbow Town Medium at 36% and Car World High at 3% missed the four-point per-course tolerance in this small sample. Fifth place on the starting grid also remained difficult. Its initial gap and a car directly ahead can delay the first pass. Recheck with human steering and larger samples before further tuning.

```text
Grid slot 1 to 5
Low 48.8% 46.2% 43.8% 43.8% 19.4%
Medium 37.5% 34.4% 35.0% 33.1% 16.9%
High 8.8% 8.1% 11.9% 9.4% 1.9%
Speed level
Low 35.6% 36.2% 35.6% 46.9% 47.5%
Medium 27.5% 27.5% 30.0% 35.0% 36.9%
High 5.6% 9.4% 5.6% 6.9% 12.5%
Car model
Low 33.7% 37.1% 46.1% 37.1% 39.3% 41.6% 46.1% 39.8% 42.7%
Medium 22.5% 28.1% 36.0% 31.5% 29.2% 36.0% 34.8% 34.1% 30.3%
High 4.5% 5.6% 6.7% 11.2% 9.0% 14.6% 6.7% 4.5% 9.0%
```

### Test coverage

The headless suite passed 196 assertions per project. The 95th percentile of race simulation and driver decisions was 0.234 ms over 18,284 steps on a Mac with an Apple M3 Max using the desktop Godot editor in headless mode. This excludes drawing, sound and UI. The projects also passed the existing 3,610 simulation checks, 140 endurance drives, Nitrox, engine audio, World Tour and save-retry tests. Browser touch controls passed the separate input suite.

The local macOS export passed signature verification, the five-camera race walkthrough and the existing drive smoke test. The Web export was exercised in Chromium, including a saved best after reloading. The local test origin blocked the existing analytics request. Windows and Linux builds passed export and archive checks. Native play on those two systems remains unverified.

### Further balance work

Run the full 60,000 held-out starts with fresh seeds, followed by the planned pilot with 120 volunteer drivers. Check slot effects, assist and input settings, frame budgets with mirrors and sound, and replay consistency at 30, 60 and 120 fps across platforms. These preview measurements cannot establish a real player's odds.
