# Race the Computer

**RaceItUp / Proposed game mode / Review draft 1.0**

Choose a map and race four computer drivers. All five cars share the road, the clock and the rules. First across the line wins. A player can win twice in a row on High.

## What the difficulty setting means

| Difficulty | Target first place | Over 100 comparable starts | How it should feel |
| --- | --- | --- | --- |
| Low | 40% | About 40 wins | There is room to recover from a missed pass. |
| Medium | 30% | About 30 wins | Clean overtakes and a well-timed boost matter. |
| High | 10% | About 10 wins | Rivals close gaps quickly and save Nitrox for clear road. |

These are three separate targets for the same reference group of players. Each measures the chance of beating **all four opponents**. With five equally matched drivers, the baseline is 20%. Low and Medium therefore give the reference driver an advantage. High puts them up against a stronger field.

> The game never picks a winner. Tune how the rivals drive before the start. Once the lights go out, position follows from driving, contact and elapsed time. Never force a loss, alter top speed or move a rival to meet a quota.

## Proposed first release

- **Drive → Race the Computer → Map → Difficulty → Go.** Start with the player's garage car. Keep the last map, distance and difficulty for the next race.
- **Eight maps.** Use all seven existing race courses plus a marked outer-ring race on World Tour. Keep open exploration available in Free Roam.
- **Offline single player.** Cover macOS, Windows, Linux and the browser. Retain existing keyboard, mouse, touch, camera, sound and accessibility options where supported.
- **Independent results.** Show position, time, gaps and points. Every player may finish. No elimination, campaign locks, repair fees or loss of existing progress.

## Decisions for review

Approve the race format, equal vehicle rules and win-rate measurement plan as a design direction. The numerical AI settings below are starting values for future tests. No game changes, field trials or release are part of this document.

---

# Maps and starting grid

## A closed road for five cars

Reserve all four lanes for forward racing. Remove ordinary traffic, including oncoming cars, from this mode. Keep the scenery, weather patches, hills, edges and day/night cycle. This leaves space for real overtaking and removes unrelated traffic from the win-rate calculation.

| Course | Collectible | Race layout |
| --- | --- | --- |
| Sunny Coast | Shell | Point to point with the existing sandy shoulders |
| Orchard Hills | Apple | Point to point with hills and grass edges |
| Pine Valley | Pine | Point to point with hills and damp sections |
| Rainbow Town | Prism | Point to point through town |
| Snowcap Pass | Snowflake | Point to point with the steepest course profile |
| Candy Circuit | Toffee | Point to point through the candy scenery |
| Car World | Mini car | Point to point past the pit garages |
| World Tour | Globe | One outer lap through ten landmark sectors |

Use **1, 2, 3 or 5 km** on the seven distance courses, defaulting to 2 km. In World Tour, mark the existing 420 m outer radius with arrows and barriers at connectors. The centreline lap measures 2 × π × 420 = **2,638.94 m**. Display “1 lap · 2.64 km”. Leave the inner road, shortcuts, scenic passes and star hunts to Free Roam.

## Fair starts

Use a 2–2–1 standing grid. Line up the first row at 0 m, the second at −9 m and the last car at −18 m. Use lanes 1 and 3, then 2 and 4, then either centre lane. Mirror the layout across seeds. Lane centres are −5.25, −1.75, +1.75 and +5.25 m. Align each front bumper with its station.

- Assign each driver one slot by seeded shuffle. Balance the player's five slots in testing. A rematch keeps the grid and seed. A fresh race reshuffles both.
- Load every car before the 180-tick countdown. Hold each in place until Go. Accept held throttle at launch. Start all tanks full, health at 100 and elapsed time at zero.
- Leave room behind the start for all three rows. Use a shared finish line. The rear row travels an extra 18 m, worth 0.43 s at 150 km/h even before passing costs. Measure win rate by slot and revise spacing if the grid dominates.

---

# Vehicle physics

## One simulation for every driver

Use the current 60 Hz driving model. Give each entrant its own chassis, drivetrain, wheel loads, steering, health, fuel and input state. Share one course, world clock and set of contact events. Computers may request throttle, brake, reverse, steering and boost. They cannot write speed, position or grip directly.

| Speed level | Base cap | Full Nitrox | Acceleration scale |
| --- | --- | --- | --- |
| First Drive | 90 km/h | 150 km/h | 24 / 32 |
| Explorer | 120 km/h | 180 km/h | 26 / 32 |
| Cruiser | 150 km/h | 210 km/h | 28 / 32 |
| Racer | 180 km/h | 240 km/h | 30 / 32 |
| Champion | 210 km/h | 270 km/h | 32 / 32 |

Opponent difficulty and speed level are separate. Default to the player's selected unlocked speed level. Apply the same level and maximum-speed setting to all five cars. Preserve driver assistance. At a limit below the base cap, boost may have no headroom. Explain that in setup and retain the limit.

## Motion on each tick

1. **Sample the surface.** Use the same world coordinates for all four wheels of every car. Asphalt, gravel, grass and sand have dry coefficients of 1.00, 0.78, 0.68 and 0.61. Multiply each by (1 − 0.24 × dampness). Weight by the existing wheel loads and clamp total grip to 0.52–1.00.
2. **Apply wheel force.** Scale model force by the level factor, gear ratio, shift dip and RPM torque curve. In m/s², drive acceleration is the smaller of force / mass and 9.81 × grip × (1.03 − 0.075 × |slip|). For forward acceleration subtract 9.81 × grade before applying the existing rate floor and governor. At full grip on flat ground the manual brake removes 78 km/h per second, assisted braking 48 and coasting 10.
3. **Steer and integrate.** Keep the road-relative bicycle model. Requested yaw rate is speed in m/s × tan(steering angle) / wheelbase. Retain speed-sensitive steering lock, load transfer, camber, slip, suspension, lateral limits and edge response. Apply the existing six-speed shifts and downshift hysteresis.
4. **Advance once.** On a distance course, signed progress changes by speed in km/h ÷ 216 per tick. At 270 km/h that is 1.25 m. Apply lateral velocity separately. Reversing reduces progress. Weaving cannot shorten the course. Use angular progress for World Tour.

> Braking example. At 90 km/h, v = 25 m/s. With grip 1 and zero grade, b = 78 / 3.6 = 21.67 m/s². The stopping distance v² / (2b) is 14.42 m, plus 7.50 m for a 0.30 s delay. At grip 0.76 the combined distance rises from 21.92 m to 26.48 m. Allow additional space for active boost.

---

# Nitrox, contact and repair

## Identical Nitrox budgets

Each tank starts with 6,000 units. Spend 20 per active tick. Recharge 5 per eligible forward tick without braking or boosting. A full tank lasts 5 seconds and takes 20 seconds to refill. Keep the 1.5 s rise and 1.2 s fade. Use the same control release and rearm rules for all drivers.

> Move ramp r toward 1 over 90 ticks or toward 0 over 72. Power = r² × (3 − 2r). Speed = min(user cap, base + 60 × power × max(base, 0) / level cap). A Cruiser at 150 km/h reaches 180 at half ramp and 210 at full power.

At constant 150 km/h base speed, holding boost for five seconds and letting it fade adds about 80.83 m over unboosted driving. Stop consumption on release. Assistance suspends boost while blocked. Require rearming after manual braking, depletion and a crash. Give rivals the same residual momentum. No drafting bonus, infinite refill or difficulty multiplier.

## Resolve both cars together

- **Detect.** Five cars yield 5 × 4 / 2 = 10 possible pairs per tick. Use the existing swept oriented boxes with model half-extents and road headings. Test both cars' motion. A pair closing at 150 km/h covers 0.69 m in one tick, enough to miss a glancing contact with end-frame checks.
- **Respond.** For unit normal n from A to B, closing speed c = max(0, (vA − vB) · n) in m/s. The normal impulse J = 1.12 × c / (1/mA + 1/mB). Apply −Jn/mA to A and +Jn/mB to B before the shared handling limits. Keep tangential motion and bounded yaw. Separate overlap by inverse mass, respecting road edges. Never reward a shove with persistent extra engine power.
- **Damage.** For A, use share = clamp(2mB / (mA + mB), 0.78, 1.22). Bumper loss = clamp(round(7 + 1.35 × c × share), 8, 80). Swap masses for B. Equal masses closing at 10 m/s lose 21 health each. Retain the direct head-on rule and lighter scrape wear. Count one impact per contact episode and use existing cooldowns.

## Crash recovery

At zero health freeze only that racer. Repair for 120 ticks, count down for 120, then protect for 300. The race clock runs throughout. Rejoin at or behind the impact, never beyond an unearned gate. Clear the occupied lane immediately during repair. Choose a safe gap at release across all four lanes. Never relocate another racer to make room. Let protected cars pass through others without pushing them. If still overlapping at expiry, defer contact for that pair only until clear.

---

# How the rivals drive

## Four independent drivers

Give each rival a distinct name, number and livery. Draw four different cars from the eight models the player did not select. Rotate four styles across cars and starting slots so no style always starts in front. A patient driver waits for a clear exit, a passer changes lanes early, a sprinter boosts off the line and a finisher saves charge for the last straight.

| Initial tuning range | Low | Medium | High |
| --- | --- | --- | --- |
| Launch response after Go | 0.45–0.80 s | 0.25–0.55 s | 0.12–0.30 s |
| Delay before a tactical response | 18–30 ticks | 10–18 ticks | 5–10 ticks |
| Clear-road pace as a share of base cap | 88–99% | 93–100% | 97–100% |
| Target following time | 1.35 s | 1.05 s | 0.80 s |
| Chance of missing a safe passing opportunity | 24% | 13% | 4% |
| Minimum clear road sought before boost | 3.0 s | 2.3 s | 1.7 s |

Roll missed opportunities once per distinct opening. Allow another decision after the gap closes and reopens. Vary pace by driver and sector, with smooth throttle changes. Sample the whole field from a mix of pace profiles so one exceptional rival does not decide every Low race. Use delayed observations for tactics and immediate safety checks every tick. Convert pace to legal controls by easing off above target and reapplying throttle 2 km/h below it. Never impose a new physics cap.

## Following and overtaking

1. **Measure the gap.** Subtract both projected half-lengths from longitudinal separation. For positive closing speed, time to contact = clear gap / closing speed. Otherwise treat it as infinite. At 30 m and 10 m/s closing, there are 3 seconds to act.
2. **Reserve stopping room.** In metres and seconds use 2 + max(v × headway, v × response delay + max(0, v²/(2b) − u²/(2bLead))) for follower speed v and leader speed u. Use grip- and grade-adjusted available deceleration b, conservative leader braking and extra room for Nitrox fade. Predict a full stop with the actual physics before committing.
3. **Choose a lane.** Compare staying, left and right over the next three seconds. Reject unsafe front or rear gaps, occupied crossing paths, edges and unsafe reentry. Prefer the greatest safe progress, requiring at least 2 m improvement for a voluntary move. Break equal claims by earlier commitment, then seeded priority. Respect a one-second cooldown except to evade danger.
4. **Execute.** Steer progressively, brake if boxed in and abort if the exit closes. Never read future human inputs, deliberately ram, coordinate a blockade or teleport a stuck rival. After five seconds stuck with an open route, use the normal timed recovery.


---

# Timing and race position

## Shared tick order

Use one race director. Read player inputs and rival decisions from the same snapshot. Predict all five movements, then resolve swept contacts, pickups, route gates and finish crossings in time order. If contact changes a trajectory, recompute its remaining segment. At the same instant, resolve contacts before gates and finishes. Damage from simultaneous pairs must be independent of driver update order.

Use stable entrant IDs to order equivalent physics operations. Limit repeated resolution of resting contacts and validate pileups. A car that has finished cannot cause a later collision. Pause and focus loss freeze the entire race, including planning delays, ramps, repairs and protection. Rendering, audio, the minimap and camera selection never advance the clock.

## Measuring progress

- **Timing point.** Use the centre of the front bumper projected onto the route. Place that point on each grid station. Measure a forward crossing of the timing plane inside legal road bounds. Never count a spawn, position correction, reverse crossing or repair as a finish.
- **Straight routes.** Sort unfinished racers by signed longitudinal station, including grid offsets. Clamp only the distance display. Use the same road coordinate for the arch, minimap, AI look-ahead and pickups.
- **World Tour.** Accumulate signed unwrapped angular change around the outer ring. Multiply by 420 m. For example, moving forward from 359° to 1° adds 14.66 m. Require the ten sector boundaries in sequence, counting the final return to the start as gate ten. Ignore reverse and duplicate crossings. Cap credited progress at the next unpassed gate. Use circular distance for collisions even across the start seam.
- **Order.** Finished racers rank first by crossing time. Rank the rest by credited station, retaining previous order for exact live ties. Smooth only the HUD. Racing order and gap calculations always use raw progress.

## Photo finishes

For a forward segment from s0 to s1 that crosses finish station L, fraction f = (L − s0) / (s1 − s0). Multiply f by that segment's duration and add its start time. In a full tick after N completed ticks, the crossing time is (N + f) / 60 seconds.

> At 50 seconds, A goes from 1,999.6 to 2,000.6 m and B from 1,999.4 to 2,000.4 m. A finishes at 50.00667 s, B at 50.01000 s. Both may display 50.01. A wins by 3.33 ms.

Store crossing times rounded once to microseconds. Show extra precision for close finishes. Equal stored times share a place, followed by the next occupied rank, such as 1, 1, 3. No tie-break by car, points, starting slot or player identity.

---

# Measuring the win targets

## Define the test population first

The proposed reference is a mixed group of regular RaceItUp players familiar with throttle, steering and Nitrox. Give everyone two practice drives. Vary the order in which each player tries the three difficulties. Include novice and experienced players in separate reports. Match level, map, length, assists and controls across difficulties. Use Full speed for the main benchmark. Run a separate test set for each restricted cap and publish the differences.

For calibration, count each valid start at Go. A solo first place scores 1, a tie for first among k drivers scores 1/k, and every other result scores 0. A quit or restart after Go counts as 0. Exclude setup cancellations and verified technical failures, reporting those separately. Also report outright wins, shared wins, completions and quits so ties or abandonment cannot disguise a problem.

## Tune the whole field

| Difficulty | Target | Expected win equivalents per 2,500 starts | Acceptable overall estimate |
| --- | --- | --- | --- |
| Low | 40% | 1,000 | 38–42% |
| Medium | 30% | 750 | 28–32% |
| High | 10% | 250 | 8–12% |

1. **Establish a baseline.** Record representative driving behaviour in opt-in playtests. Build responsive test drivers from observed steering, throttle, boost and error distributions. A fixed input recording alone cannot react to a rival cutting across its path.
2. **Fit the field.** Estimate wins as total win credit / valid starts. Four opponents share track conditions and interact, so multiplying independent duel probabilities is unreliable. On comparable seeds, measure a faster and a slower field. If they bracket the target, start with faster-field share = (slow win rate − target) / (slow win rate − fast win rate). For 52% and 32%, a 40% target gives 60% faster fields. Choose the profile before Go.
3. **Check feasibility.** If the rates do not bracket a target, adjust reaction, consistency, passing or boost strategy and retest. Never alter a running race. If a low speed limit makes five cars effectively equal, report that configuration separately and preserve its cap.
4. **Freeze and verify.** Keep tuning seeds separate from validation seeds. Freeze driver models, settings and field weights before measuring the final rates. A player's history, recent losses, identity or current lead must never alter the profile.

> If one starting slot or car differs from its difficulty average by more than 5 percentage points, investigate it separately. If holding throttle alone beats High reliably, revise passing, lines and Nitrox timing before accepting the balance. A target never guarantees an individual a win.

---

# What the player sees

## Setup and racing

| Moment | Required behaviour |
| --- | --- |
| Choose | Show the saved car, course art, length, level and three opponent choices. Explain Low as more room to pass, Medium as close racing and High as quick rivals. Keep the existing solo Race and Free Roam actions. |
| Grid | Show five driver numbers and vehicle colours, mark the player as “You” and preview the four rivals. Use the existing engine growls, lights and countdown. |
| Race | Show a prominent “2 / 5”, remaining distance, elapsed time and gap to the next car in metres. When leading, show the gap behind. Keep health, Nitrox and points legible. |
| Minimap | Use the existing blue player arrow, four numbered rival markers, gold pickups and the finish. Support stacked markers and off-screen direction cues. Avoid colour-only identification. |
| Overtake | Change the position display promptly after a confirmed pass. Use one short cue. Suppress chatter on repeated side-by-side swaps and during recovery. Honour mute and Reduced motion. |
| Finish | Lock the player's place immediately. Display finish time, gap to first, points, pickups and personal best. Offer Rematch, New race and Home. No forced wait for slower drivers. |

## Finish the race at any pace

When a rival wins, the player can still finish. Show the winner briefly and keep the road clear. After the player finishes, let other racers continue behind the results panel. List them as “Racing” until they cross. If the player leaves first, retain their confirmed place and mark unresolved rivals “Unfinished”. Never invent times.

## Points and collectibles

Keep the route-specific rotating pickups at ten per full kilometre. Share positions but track collection separately for each car so a leading rival cannot remove the player's opportunity. Place six in the original driving half and four across the centre line per kilometre. Check forward swept pickup distance within 1.6 m and award each ID once per driver.

Use one seeded slot per 100 m. For the 2.64 km lap, spread 26 globes around the marked ring, excluding the grid and finish zone. Use 10 per complete kilometre and six in the remaining section.

> Race points = whole metres of credited progress, bounded by the finish, plus 100 per pickup. A completed 2 km drive with 12 pickups earns 3,200 points. Position alone decides the winner. Rival passes earn no near-miss points.

---

# Records and engineering scope

## Save one result per start

Store results per local player in a separate computer-race category. Use a stable race ID and rules version. Partition bests by course, distance or lap, opponent difficulty, speed level, speed cap and assist configuration. Keep vehicle and grid slot with the result. Preserve existing cars, logos, vinyl, profiles, campaign stamps, solo times, Free Roam and collection records.

| Data | Rule |
| --- | --- |
| Attempts | Count once at Go. Track finishes, outright wins, shared firsts, podiums and withdrawals separately. A rematch receives a new race ID. |
| Finish record | Store place, field size, precise time, gap to winner, car, points, pickups, impacts, peak speed and seed. Fastest completed time and highest finish are separate bests. |
| Save failure | Keep the result in memory, show Retry and avoid double-counting. Use the existing temporary-file and backup flow. A crash during saving must not destroy the prior profile. |
| Migration | Missing race data means an empty category. Verify switching players and upgrading existing saves. Never credit a campaign stamp, unlock a tier or erase an earlier result through this mode. |

## Where the work belongs

- **Race state.** Separate the single-driver responsibilities in `run.gd` from shared world state. Avoid five independent traffic generators. Keep one seed with distinct streams for grid, AI, pickups and cosmetics. Record settings and inputs for reproducible development tests.
- **Driving.** Reuse `handling.gd` and `vehicle_spec.gd` for all nine bodies. Extend contact resolution to two active racers. Add a course adapter for `tour.gd` and shared race placement in `pickups.gd`. Keep legacy modes on their current rules.
- **Presentation.** Connect `main.gd`, `world.gd` and the dashboard to the same standings. Update the mirror and all five views. Mix nearby opponents by distance and speed with priority for the player's engine, warnings and countdown. Limit distant detail before reducing simulation quality.
- **Storage and parity.** Extend `profile.gd` validation, player switching, backup and retry paths. Keep desktop and browser physics, race seeds, scheduling and record semantics aligned. Test touch and browser storage independently.

Keep the selected car and setup fixed during a race. Pause allows changes to sound, graphics and camera. Changing player, car, level or difficulty requires confirming a withdrawal and starting a new race.

Outside this proposal are network play, split screen, teams, new car models, weapons, paid upgrades, cloud leaderboards and changes to existing solo difficulty.

---

# Validation and delivery

## What must pass before release

| Area | Evidence required |
| --- | --- |
| Balance | For each of 8 maps × 3 difficulties, run 2,500 independent held-out starts. That is 60,000 starts, with 500 per grid slot in each cell. Balance all nine cars, five speed levels and supported lengths as evenly as possible. Report each map within ±4 percentage points and each equally weighted overall rate within ±2. Require Low > Medium > High on each map. |
| Confidence | At 2,500 independent starts and 40%, the approximate 95% margin is 1.96 × √(0.40 × 0.60 / 2,500) = 1.92 points. Report 95% intervals. For repeated playtests, resample whole players so one driver’s races stay together. Report uncertainty and differences by slot, inputs, car, length, assists and cap. |
| Human check | Start with 120 volunteer reference drivers, each driving eight races per difficulty over multiple sessions. Rotate maps and order. Require the human estimate within 5 points of target and the same ordering. Compare actual play against the simulation. If either check fails, recalibrate and retest with fresh participants. A pilot alone cannot certify a ±2-point target. |
| Fair play | Verify four persistent opponents, legal starts, safe passes, blocked lanes, equal caps, depleted tanks, wet braking, simultaneous contact, pileups, reverse crossings, seam crossings, respawns near the line, exact ties and a human finishing last. |
| Reproducibility | Replay identical seeds and recorded inputs at 30, 60 and 120 render fps. Require the same order and finish ticks on the same build. Investigate cross-platform changes in order or a timing difference over one tick. |
| Performance | Stress five cars side by side at night with mirrors, particles and audio. Budget 16.67 ms per frame at 60 fps, 33.33 ms at 30 fps on the low preset. Target race physics and AI below 4 ms at the 95th percentile on agreed reference hardware. No skipped physics ticks. |
| Regression | Check all five cameras, keyboard and touch, pause, resume, rematch, save failure and retry on each supported platform. Rerun solo simulation, endurance, World Tour, profile and drive tests with isolated saves. |

## Proposed sequence after approval

1. **Prove the race.** Build one Sunny Coast event for five cars. Validate contacts, timing, independent recovery and result order before adding further maps.
2. **Expand the field.** Add all maps, opponent styles, UI, audio, accessibility, records and platform parity. Verify World Tour barriers and rear-grid starts separately.
3. **Balance and review.** Run the held-out trials and human checks. Present results by difficulty and map, unresolved exceptions and performance measurements for release approval.

Basis for review — RaceItUp 0.9.4 development source at `f20b8b9`. Existing constants come from the project. New race rules, AI ranges and validation thresholds are proposals. No simulated or measured win rates are claimed.
