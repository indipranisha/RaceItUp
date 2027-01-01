[![RaceItUp](branding/social/banner.png)](https://raceitup.prateekdubey.in/)

# RaceItUp

Race seven circuits, explore World Tour or take an endless drive. RaceItUp is a single-player desktop game with nine cars, five camera views and five difficulty levels. Play offline with a keyboard or on-screen controls. No account is required.

**[Latest release](https://github.com/indipranisha/RaceItUp/releases/latest)** · [Website](https://raceitup.prateekdubey.in/) · [Brand kit](branding/README.md) · [Player wiki](https://github.com/indipranisha/RaceItUp/wiki) · [Controls](#playing) · [Updates and saves](#updates-and-saves) · [Build from source](#build-from-source)

| Computer | Download | Start the game |
| --- | --- | --- |
| Windows x64 | [RaceItUp-Setup.exe](https://github.com/indipranisha/RaceItUp/releases/latest/download/RaceItUp-Setup.exe) | Run Setup, then use Start → RaceItUp |
| Mac, Apple Silicon or Intel | [RaceItUp-macOS.zip](https://github.com/indipranisha/RaceItUp/releases/latest/download/RaceItUp-macOS.zip) | Extract and move the whole RaceItUp folder into your home Applications folder |
| Linux x86_64 | [RaceItUp-Linux-x86_64.tar.gz](https://github.com/indipranisha/RaceItUp/releases/latest/download/RaceItUp-Linux-x86_64.tar.gz) | Extract under your home directory and launch RaceItUp.x86_64 |

[Windows setup](#windows) · [Mac setup](#macos) · [Linux setup](#linux) · [Verify a download](https://github.com/indipranisha/RaceItUp/wiki/Installation#verify-a-download)

> **Mac 0.8.3 or 0.8.4 showing “Could not reach the release”?** Quit the game, back up **Data**, then replace only **RaceItUp.app** with the verified [latest Mac download](https://github.com/indipranisha/RaceItUp/releases/latest/download/RaceItUp-macOS.zip). [Find your save folder and follow the upgrade steps](https://github.com/indipranisha/RaceItUp/wiki/Updates-and-saves#mac-083-to-084).

## 0.11.0 · Fairer racing lines

In computer races, the marked route can start on either side of the road. The same pickup chain guides every driver and stays in place for a rematch. Missing a marked exit costs less speed, with the same penalty in each other lane. Opponents choose their pace before the start.

Keep the Data folder when installing an update. The desktop updater verifies the signed package list before installation.

[Release notes](docs/Release-0.11.0.md)

## 0.10.5 · Cinematic starts, racing lines and Champion Cup

The six-shot opening uses the cars and lighting from your race. Skip to the countdown or choose Reduced motion for a shorter, steady view.

Follow the pickup trail through bends, watch rivals change lanes and challenge the same grid again without waiting for the lineup. Completed computer races now count toward Collection.

Earn optional Solo medals, open the Champion Cup after all 35 stamps, try a timed Free Roam challenge or follow the World Tour star guide. Existing stamps stay unlocked.

[Release notes](docs/Release-0.10.5.md) · [Gameplay checks](GAMEPLAY.md)

## 0.10.4 · Save recovery and stability

- When a profile is damaged, RaceItUp rebuilds it from the last valid backup and keeps both the backup and damaged file. If repair fails, the recovered profile opens read-only.
- Older profiles with a missing unlock level can resume. Migration also checks interrupted saves.
- When another copy has changed the save on disk, the game warns you before it can overwrite the newer progress. Close the older copy and reopen the game.

[Release notes](docs/Release-0.10.4.md)

## 0.10.3 · Smoother drives and interruption recovery

- Driving across a road section now updates only the incoming piece of road. Auto graphics starts on Low when it detects the Apple software renderer.
- An interruption during the starting lineup pauses the race before the countdown. After resuming, press a control again to steer or accelerate.
- All nine recorded engines respond more smoothly to the accelerator. Passing cars fade into the distance and the Nitrox rush is quieter.
- The download page no longer loads the external metrics script. Desktop update checks request the signed release description from GitHub. Profiles and pictures stay on your computer.

[Release notes](docs/Release-0.10.3.md)

## 0.10.2 · Recorded engines and automatic shifts

- All nine cars have distinct recorded engines. The GT uses an AC Cobra 427 and the Formula car uses a Red Bull Renault V8. The Scala uses a Renault 19 recording and the Creta II uses a diesel donor.
- Engine pitch follows RPM over a narrower range. Mechanical sounds ease off at the speed limit and return as Nitrox builds.
- The automatic gearbox now adapts to your speed limit. With a 90 km/h cap, it shifts into sixth at 72 km/h and settles at 3,000 RPM at 90 km/h.

[Engine sources and credits](game/assets/Engine-Recordings.txt) · [Release notes](docs/Release-0.10.2.md)

## 0.10.1 · Road rendering, mirrors and touch controls

- The game now reuses the shape of each road section while you drive through it, cutting repeated work on hills and bends.
- The rear-view mirror refreshes immediately when switched back on. Uneven frame times no longer discard small amounts of time between updates.
- Dark paint catches a little more light along the edges at night.
- If the system cancels one touch, that control releases while your other fingers keep steering or accelerating.

## 0.10.0 · Four-car pacing and safer recovery

- Four-car races use new opponent pacing for Low, Medium and High. Rivals choose their pace before the lights change. The game keeps the same speed and Nitrox limits for everyone.
- Traffic leaves more space for a lane change at high speed. A signalling car checks the gap again before swinging back, and the extra clearance on hills now includes Candy Circuit and Car World.
- Drivers look ahead as respawn protection wears off. Opponents start leaving room before your shield ends. A repaired car stays in its current lane when several gaps are equally safe.
- In Free Roam and Solo Race, recovery takes account of a rising Nitrox boost and steering across lanes. World Tour checks the path around the ring as well.

## 0.9.9 · Speed choices and night driving

- **Settings → Random Free Roam speed** saves your choice of 90, 120 or 150 km/h. The shuffle shows your selection and any lower global limit. Regular Free Roam keeps its own level.
- **Race Against Computer** offers all three starting speeds immediately. Solo Race unlocks 180 and 210 km/h at Levels 4 and 5.
- Dark paint catches more light at night. During respawn protection the whole car blinks twice per second in Chase and Far Chase while the road stays lit. Reduced motion keeps the car visible throughout.

## New in 0.9.8 · Four-car races

You and three computer drivers line up side by side, one car per lane. A 6.4-second cinematic follows your front wheel, sweeps over the four cars and drops into chase view on your chosen map. Restarts and rematches go directly to the countdown. Select **Skip** or press **Space**, **Enter** or **Esc** to go straight to the countdown. Reduced motion uses a short, steady shot. Four-car races have their own records. The [0.9.7 benchmark](docs/Computer-Race-Calibration.md) applies to the previous five-car format.

![Four cars arriving at the Candy Circuit starting line](docs/four-car-arrival.png)

## Race Against Computer

**Speed level** offers 90, 120 and 150 km/h from your first race. Unlock Levels 4 and 5 in Solo Race to add 180 and 210 km/h. All four cars use the same speed level.

Choose **Drive → Race Against Computer**, pick a map and difficulty, then choose **Start Race**. Your garage car is selected by default. Choose **Solo Race** for the existing campaign.

Beat three computer drivers on any of the seven distance courses or take one lap around the outer ring of World Tour. Hold **W** or **↑** to accelerate, steer with **A** and **D**, and hold **Shift** with the accelerator for Nitrox. The numbered cars on the map match the starting grid. Collectibles add 100 points each. First across the line wins.

**Rematch** repeats the field and grid. **New Race** reshuffles the rivals. Find personal bests under **Drive → Race Against Computer → Race records**. Your campaign stamps and solo times stay separate.

## First drive

Enter a nickname and choose **Drive → Solo Race → Play** for Sunny Coast. Hold **W** or **↑** after the countdown. Steer with **A** and **D** or **←** and **→**. The finish line is 2.00 km away. There is no time limit.

For a first ride with a younger child, turn on **Settings → Assisted cruise** to let them focus on steering. **Free Roam** opens every route and difficulty without changing campaign stamps.

![RaceItUp 0.9.5 Home](docs/home-095.jpg)

## Earlier improvements in 0.9.5

- Rotate the car on [Home](docs/home-095.jpg) or in My Car to see the new wheel designs, brake hardware, paint reflections and seated driver. The [Creta II](docs/creta-ii-bodywork.jpg) and [Scala](docs/renault-scala-rear.jpg) have reshaped panels and raised door handles.
- Choose **Cockpit** to see the contoured dashboard and gloves. Compare the [Creta cabin](docs/creta-ii-dashboard.jpg) with the [Formula switch panel](docs/formula-cockpit.jpg).
- The desktop splash, Home and About show the version under the U.

## New in 0.9.4

- If RaceItUp cannot save a finish, Free Roam exit or settings change, choose **Try again** after freeing space or restoring write access. **Continue unsaved** keeps changes for this session. A later successful save includes them. Closing the desktop game with a failed save requires an explicit choice.
- Traffic leaves larger passing gaps at speed and rechecks the return lane while signalling. World Tour resolves frontal impacts ahead of simultaneous scrapes.
- Windows Setup stages the runtime, launcher and uninstaller before replacing the installed files. On an installation error it attempts to restore the previous files, shortcut and uninstall information. It leaves player data in place.
- Version 0.9.4 introduced a 15 Hz paint effect, replaced by a slower whole-car blink in 0.9.9. Choose **Settings → Reduced motion** for a steady effect.

## New in 0.9.3

Choose **Update → Update & restart** to install the release and keep your drivers, cars and records. See [build checks](docs/STATUS.md) for test coverage.

- Press **V** to choose **Far Chase** after Bumper. It sits higher and farther back so you can see approaching traffic. Your regular driving view survives a restart.
- The garage and race share rebuilt Creta II and Scala bodies. Cockpits have model-specific lighting, shift lamps and smoother steering. Nitro jets, tyre compression, glass and scrape highlights respond to driving.
- World Tour has four additional scenic passes. Regional sounds crossfade. Open-air sounds recede under cover.
- Auto graphics can ease the load on the 3D renderer during sustained slowdowns and restore resolution when frame times improve. The HUD stays at full resolution.
- Hold **Shift + W** or **Shift + Up** for Nitrox. When traffic assistance slows you, boost pauses and resumes as the road clears. After manual braking, release and reapply boost.

## New in 0.8.11

- Collectibles now appear across all four lanes. Each kilometre has six in your lanes and four in oncoming lanes. Watch the minimap for gold diamonds and pick your moment to cross. Each item still earns 100 points.
- The update window now says **RaceItUp Update Agent**. On Mac, a bundled helper with the same name checks for updates and downloads the package. Older versions may still show `curl` while downloading this update.

![A toffee across the centre line on Candy Circuit](docs/oncoming-toffee.png)

## New in 0.8.10

Collect a souvenir every 100 metres, earn 100 points and open the trophy on Home to see **Collection**. Each player has ten cards with their best pickup counts, World Tour stars and a personal-best trophy. Listen for a different engine when each of the nine cars rolls in. The revised controls and collection are also available in the [browser edition](https://raceitup.prateekdubey.in/run/).

![All ten collectible cards](docs/collection.png)

## New in 0.8.9

- Open [My car → Car → Team, name & logo](docs/garage-identity.png) to edit your team name (20 characters) and windscreen decal (12 characters). Choose initials, upload an image or reuse Saved art. **Done** saves the design. Removing a team logo leaves the manufacturer's badge, rear plate and vinyl layers intact.
- After a repair and countdown, a [gold shield and time bar](docs/respawn-shield.png) show five seconds of protection in every view. Chase and Bonnet also show a pulsing body finish. Reduced motion keeps the effect steady.
- Assisted braking considers the length of both cars, road grip, closing speed and Nitrox coast. Traffic leaves space at hill crests and checks the return lane again before weaving back. Glancing bumper hits account for the angle of impact and vehicle mass. Direct head-on collisions still require repair.

## New in 0.8.8

**My car** now has three tabs — Car, Paint and Vinyl. The Badge editor has been removed. Existing designs remain saved, and you can still upload and reuse pictures in **Vinyl → Saved art**.

The [paint selection tick](docs/garage-paint.png) stays visible on light and dark colours. All 20 vinyl symbols use the same artwork in the picker and on the car, so missing font characters no longer appear as numbers. Race numbers 01–12 remain available.

## New in 0.8.7

The new RaceItUp logo appears at startup, above your car on the home screen and in [Settings → About](docs/brand-about.png). The Mac app, Windows installer and Start shortcut, and Linux launcher use the matching icon.

Choose **Update** on the home screen to install the release. Your player profiles, scores, settings and custom car designs carry over. Driving physics and speed limits are unchanged from 0.8.6.

## New in 0.8.6

Try the same bend in a hatchback, a truck and the Formula car. Their weight, turning radius, acceleration through six gears and response to bumps differ. All nine cars retain the existing speed limits. The inner front wheel turns more sharply than the outer wheel. Braking loads the front tyres and accelerating loads the rear. Hard turns can cause a small slide, with automatic stabilisation to help you recover.

- **Road feel.** Hills affect acceleration and banked bends help the car turn. Each wheel reacts separately to bumps, potholes and kerbs. Look for sand along Sunny Coast, grass on the Orchard Hills and Pine Valley shoulders, and gravel on other routes. Brake earlier on the darker wet stretches of Pine Valley, Rainbow Town, Snowcap Pass and World Tour.
- **Contact.** Glancing impacts can turn and push both cars. A barrier nudges you back towards the road. Scraping costs about 1.5% of entry speed, increasing to 7% after half a second of continuous rubbing. Dents stay on the affected panels until repair or a new drive.
- **Comfort and performance.** Chase shows sparks near the contact. Other views show them at the screen edge. Reduced motion keeps the sparks steady and softens body movement. Low graphics runs the same 60 Hz handling simulation with fewer visual effects.

The handling values are tuned for play. For a gentler start, use First Drive with Assisted cruise and a lower maximum speed.

![Sparks as two cars brush on Sunny Coast](docs/physics-contact.png)

## New in 0.8.5

Every drive starts at **100% health**. Look below the distance counter in any driving view. The percentage on the right shows remaining health. A brief negative number beside the heart shows how much the last contact cost, unless Reduced motion is on. A side brush costs 3–7 points depending on relative speed. If the cars keep rubbing, damage repeats every 0.45 seconds, but a continuous scrape counts as one bump. Sparks trail from the contact point. **Reduced motion** turns them off.

A direct head-on impact takes all remaining health. Other bumper impacts cost 8–80 points based on relative speed. At zero health the car stops for two seconds of repair. It returns at full health for the two-second countdown, then gets five seconds of protection. These rules apply in races, Free Roam and World Tour.

![A side scrape leaves the player driving at 97% health](docs/contact.png)

Open **My car → Car** and drag to inspect the rebuilt [Creta II](docs/creta-garage.png) and [Renault Scala](docs/scala-garage.png). The Creta has [three recessed projectors on each side](docs/creta-front.png) and a [roof spoiler with an integrated brake light](docs/creta-rear.png). Choose **Horn → Creta Signature → Test** to preview the recreated dual-tone horn, then choose **Done**. Press **H** while driving. New Creta designs start with this horn. Existing cars keep their saved horn choices. All five horns work offline.

The [live map](docs/creta-map.png) sits above the steering buttons in every driving view. The blue arrow shows your car. Orange dots show oncoming cars and cream dots show traffic going your way. A checkered strip marks the approaching finish in a race. Free Roam has no finish line. World Tour shows the road loops, stars and next gate.

Candy Circuit has soft chimes and bubbling water. Car World has a passing coaster and distant spectators. These original ambient loops follow the **Sound** volume. Traffic leaves more room at speed and cancels a return lane change if you catch up. Crossing the finish line ends the race, including an exact tie with a collision.

The updater checks a signed manifest. Apple notarization, Windows publisher signing and testing on a physical lower-end PC remain open.

## New in 0.8.4

The game opens with a centered [RaceItUp logo](game/assets/boot.png) on a transparent background.

Choose **Drive → Solo Race → Car World → Play** to drive through a tyre arch, past pit garages and under a moving car coaster. Sunny Coast, Orchard Hills, Pine Valley, Rainbow Town and Snowcap Pass have new scenery, lighting and road surfaces. Candy Circuit stays sixth. World Tour remains separate.

![Car World theme park](docs/car-world.jpg)

Upgrading keeps your previous stamps and unlocked levels. Each new level now has seven stamps to earn. Keep a backup of your Data folder before upgrading if you plan to return to 0.8.3. That version cannot read Car World stamps. See the [map gallery and scope 1.3 review](docs/SCOPE-1.3-AUDIT.md).

## Speed limits

With **Settings → Maximum speed → Full speed**, the speed limits in km/h are

| Level | Normal | Full Nitrox |
| --- | ---: | ---: |
| 1 · First Drive | 90 | 150 |
| 2 · Explorer | 120 | 180 |
| 3 · Cruiser | 150 | 210 |
| 4 · Racer | 180 | 240 |
| 5 · Champion | 210 | 270 |

The cockpit and dashboard now read up to 300 km/h. Existing speed limits carry over.

![Level 5 at full Nitrox in sixth gear](docs/level-5-nitrox.png)

## Candy Circuit

Candy Circuit runs through a mountain park with a moving Ferris wheel, glass-fronted pavilions, flowering verges and illuminated rainbow arches. The striped sweets are coiled in 3D. The circuit uses textured asphalt and painted kerbs.

![Formula car on Candy Circuit](docs/candy-circuit.png)

[See the same section at night](docs/candy-circuit-night.png)

## Driving

- Press **V** to switch to Cockpit. The driver's gloved hands follow the steering wheel. Raised speed and RPM gauges sit above the rim. The centre display shows km/h and the current gear.
- Listen for a short rev when a car rolls in, when you switch models in **My car**, and during the countdown. Each model has a different [CC0 field recording](game/assets/Engine-Recordings.txt). The GT uses an AC Cobra 427 and the Formula car uses a Red Bull Renault V8. The Scala uses a Renault 19 recording and the Creta II uses a diesel car recording of unspecified make. Engine pitch follows RPM. Acceleration brings out more mechanical detail, which fades when you lift off or reach the speed limit. Lower **Music** in Settings to hear the shifts more clearly.
- The automatic gearbox uses the lower of the level’s top speed and your **Maximum speed** setting. It shifts into sixth at 80% of that speed. With a 90 km/h cap, you’ll hear the last upshift at 72 km/h and settle at 3,000 RPM at 90 km/h. Nitrox raises the revs in sixth without changing the shift points.
- Crossing a lane line makes a quiet swish. Press **H** for the horn and **Space** to brake. Slowing down from high speed adds a tyre skid.
- Hold **Shift + W** or **Shift + Up** to build boost. In Chase, exhaust plumes grow with power. On Balanced and High, motion blur stretches the roadside while leaving the instruments clear.
- During protection, the car blinks twice per second in Chase and Far Chase. Bonnet keeps the nose visible with a warm pulse. The minivan has a glowing front sill in Bonnet view. **Settings → Reduced motion** keeps the protected finish steady and disables speed blur and camera zoom. The shield timer stays visible in every view.

![Boost in Chase on Rainbow Town](docs/nitrox.png)

## Cars, courses and players

- Drag the car at Home or in **My car** to turn it. **Settings → Reduced motion** skips the opening drive-in and sparkles.
- Choose the **Race car GT**, **Formula 1**, **Sedan · Renault Scala** or **SUV · Creta II** in **My car**. The last two are original interpretations inspired by the [Scala](https://www.autocarindia.com/car-reviews-amp/renault-scala-review-test-drive-and-video-312968) and the [second-generation Creta](https://www.autocarindia.com/car-reviews/2020-hyundai-creta-review-test-drive-416610).
- Release A, D, Left or Right to hold your position across the road. Turn on **Settings → Lane centring** for help returning to the nearest lane. **Assisted cruise** controls forward motion separately.
- Race through the rainbow arches of **Candy Circuit**, the sixth course in every difficulty tier. World Tour is under **Drive**.

### Sharing the game

The first nickname takes over the existing records, stamps and unlocked levels. The game remembers the most recent player. Use the person icon at the top right of Home or a drive to pick a saved name or add another one. Selecting another driver saves Free Roam results and starts a fresh drive. An unfinished race earns no stamp. If the new player has yet to unlock that tier, choose another race. Back resumes the same drive.

Open the trophy for **Personal** bests and the last result by event. **Global** ranks the players saved in this installation by their best result for the selected drive and statistic. It works offline. Names, records, stamps and tier unlocks are separate. Cars, artwork and settings are shared. Clearing records affects the active driver only.

![Two local drivers ranked by finish time using sample results](docs/leaderboard.png)

For an existing installation, choose **Update → Update & restart**. If upgrading from a version before 0.8.1, enter a nickname to keep your existing progress under that name. Before a manual upgrade, close the game and back up the **Data** folder. Keep that backup if you plan to return to an older version, since earlier builds cannot read nine-car saves.

## Distance racing

Choose **Drive → Solo Race → Play** for a 2.00 km lap. Cross the chequered line to earn the stamp. The small clock records your finish time. There is no time limit. Change **Settings → Race distance** before starting to choose 1, 2, 3 or 5 km. Free Roam stays endless and World Tour keeps its optional gate challenge.

The cockpit has backlit speed and RPM dials, raised needles, a digital readout and a simulated gear indicator. Other driving views show a speed arc and a segmented Nitrox gauge. The 20 original tracks now run at 136–156 BPM with drums, syncopated bass, five lead sounds and a second section that adds percussion and backing chords. Use **Settings** to adjust music separately from driving sounds.

The original five Blender bodies have smoother panels, revised glass and paint reflections, door seams, handles, grilles and lights. The route and camera cards show the current game. The body corrections are baked into the vehicle meshes before export.

![Revised SUV bodywork in the garage](docs/coachwork.png)

## Upgrading from timed races

Choose **Update → Update & restart**. The installer keeps your cars, records, settings and map stamps in the Data folder. Your first new race defaults to 2.00 km. Scores from timed races remain under their previous categories.

## World Tour

Select **Drive → World Tour** to start in Paris. Hold W or Up to follow the highway. Drive under Tower Bridge, pass Big Ben and the Statue of Liberty, then visit Giza, Dubai, Agra, the Alps, Mount Fuji, Sydney and Island Bay. The two loops and fourteen connecting roads form one continuous island. The outer loop has two-way traffic. The inner loop takes you through covered passes along the lake.

![London approaching Tower Bridge and Big Ben](docs/world-tour.png)

- Follow the pink connections on the map around New York, Dubai, Sydney and Island Bay. Cross the middle of each scenic pass to turn its marker green and earn 250 points once per tour.
- Collect 30 gold stars across the loops and shortcuts. Follow the cyan marker to the first gate in Paris, then clear ten gates within four minutes. You can retry indefinitely and keep exploring. Stars and gates reset on a new tour.
- Watch for star signs at the junctions. Driving forward on Levels 1 and 2 or with steering assistance on, tap Left just before a junction on the outer ring or Right on the inner ring. The car follows the link. Reverse cancels the assist. To choose a different tier, open **Drive → Free Roam**, pick the level and select **World Tour**.
- Race courses have their own stamps. World Tour is an endless drive.
- Keyboard driving dims the touch pedals and arrows. Move the mouse or touch the screen to restore them. The odometer shows forward distance in kilometres to two decimals.

## About RaceItUp

Open **Settings → About** and select [raceitup.prateekdubey.in](https://raceitup.prateekdubey.in/) to visit the official website in your browser. You can preview driving views, explore the maps, find keyboard controls and download the latest desktop release. The game still works offline.

## Records and saved designs

- Open the trophy on Home to switch between **Personal bests** and **Last drive**. Finish, split and boost times now show hundredths of a second.
- **My car → Car → Turn tyres** previews both steering limits. Choose **Vinyl → Saved art** to reuse a picture from another car without the original file.
- Landmarks change order on later laps and stay in place when reversing. Traffic leaves wider passing gaps and gives extra room near crests. Other cars have rotating wheels. The dashboard and trim vary by body style.
- Save writes are checked before rotation. If an interrupted update leaves a complete temporary profile in place of the primary, the game can recover it.

## Download and install

Use the [latest public release](https://github.com/indipranisha/RaceItUp/releases/latest). Choose your [desktop package](#raceitup). The packages include the game engine, sounds, models and textures. Playing is offline. The update check contacts GitHub. No account is needed to play.

The game uses Godot 4.4.1 and a desktop OpenGL 3.3 compatible driver. This is a playable alpha. This version has been tested on Apple Silicon with native graphics and FMOD. See the [desktop installation checks](https://github.com/indipranisha/RaceItUp/actions/workflows/desktop.yml) for all three platforms. Windows and Linux still need hands-on graphics and audio testing. File hashes are available in [SHA256SUMS](https://github.com/indipranisha/RaceItUp/releases/latest/download/SHA256SUMS). Stop if the hash differs or your computer reports that the file is damaged.

### Windows

The Windows game and installer have no publisher signature.

1. Close any running copy. Run **RaceItUp-Setup.exe** from Downloads and choose **Install**. This per-user installer works offline and includes the Godot runtime. No separate Godot, Python or NSIS installation is required to play.
2. Choose **Run RaceItUp** on the last screen or open it from Start. If Windows flags an unknown publisher, verify the download and follow your device's security policy.
3. Keep the default install directory, `%LOCALAPPDATA%\Programs\RaceItUp`, for automatic updates. To upgrade from an older build without the Update button, run Setup once. To uninstall, use Settings → Apps → Installed apps → RaceItUp. Choose **No** when asked to delete saved data if you want to keep it.

Check the downloaded file in PowerShell.

```powershell
Get-FileHash "$HOME\Downloads\RaceItUp-Setup.exe" -Algorithm SHA256
```

### macOS

The Mac package is ad hoc signed and has no Apple notarization. If you already have the game, follow the [manual upgrade instructions](https://github.com/indipranisha/RaceItUp/wiki/Updates-and-saves#mac-083-to-084) before replacing anything.

1. For a first install, double-click **RaceItUp-macOS.zip** in Finder. Move the extracted **RaceItUp** folder into **Applications** inside your home folder. Create that folder if needed. Keep the game in a writable location.
2. Open **~/Applications/RaceItUp/RaceItUp.app**. If macOS blocks the app, review the security message and the file hash. See [Apple's instructions for downloaded apps](https://support.apple.com/en-us/102445).
3. For manual upgrades, replace only **RaceItUp.app** inside the folder. Keep **Data**. To uninstall, remove the app bundle. Move the whole folder to Trash only if you also want to remove your saves.

```sh
shasum -a 256 "$HOME/Downloads/RaceItUp-macOS.zip"
```

### Linux

**Upgrading from 0.5.x or earlier on Linux** — Extract the full archive once to install the FMOD shared libraries beside the game. The older in-game updater only replaces the executable. Keep your existing Data directory.

Use an x86_64 graphical desktop with working OpenGL and audio drivers. The archive includes the engine. It uses the system display, C runtime, audio libraries, tar and sha256sum. From a terminal, check the hash, then extract and launch as your normal user.

```sh
sha256sum "$HOME/Downloads/RaceItUp-Linux-x86_64.tar.gz"
mkdir -p "$HOME/.local/opt"
tar -xzf "$HOME/Downloads/RaceItUp-Linux-x86_64.tar.gz" -C "$HOME/.local/opt"
chmod +x "$HOME/.local/opt/RaceItUp/RaceItUp.x86_64"
"$HOME/.local/opt/RaceItUp/RaceItUp.x86_64"
```

If launch fails, run `ldd "$HOME/.local/opt/RaceItUp/RaceItUp.x86_64"` and install any missing system libraries through your distribution. Manual upgrades use the same extraction command after closing the game. To uninstall, remove the executable and bundled FMOD libraries and retain **Data** for a future reinstall. Source installs also create a shortcut in `~/.local/bin`, a desktop entry in `~/.local/share/applications` and an icon in `~/.local/share/icons`.

### Updates and saves

Open **Update** on Home to see the installed version in **RaceItUp Update Agent**. On macOS, that same name identifies the process checking for and downloading RaceItUp updates. When the green dot appears, select **Update & restart**. The game saves your profile, verifies the package and reopens at Home. Select **Not now** to keep playing. You can cancel during the download.

If you see **Could not reach the release**, choose **Try again**. If the check keeps failing, compare **Settings → About** with the [latest release](https://github.com/indipranisha/RaceItUp/releases/latest) and follow the [manual update guide](https://github.com/indipranisha/RaceItUp/wiki/Updates-and-saves). A failed check can leave the green dot hidden even if a newer release exists.

**Mac change in 0.8.5.** The updater uses the system HTTPS client to try alternate GitHub download addresses when one is unreachable. The published 0.8.3 and 0.8.4 apps retain their original updater.

The game checks the latest stable release at startup, every five minutes and on demand. An unsuccessful check retries automatically, starting after 20 seconds. Returning to Home or bringing the app back into focus triggers a fresh check after 30 seconds away from the last check. A race is never interrupted by an automatic install. If GitHub is unreachable, you can still play. An editor checkout can check for new versions but must be updated with Git.

Keep the entire RaceItUp folder in a location your account can write to. Scores, statistics, stamps, cars, uploaded artwork, settings and other game preferences live in **Data/profile.json** inside the installation folder. **Data/profile.json.bak** holds the previous save. Make a backup of Data with the game closed before moving computers or reinstalling. If you move just the Mac bundle into a general Applications folder, it looks for a sibling `RaceItUp/Data`. Editor play uses `.player/Data` in the checkout. Godot may maintain separate system logs and shader caches.

On the first launch with no local profile, the game checks the previous Godot save folder and copies the first valid profile or backup. The original is left intact. Old builds should be closed before migration. Copies installed in different directories have separate profiles.

| System | Previous profile directory |
| --- | --- |
| Windows | `%APPDATA%\Godot\app_userdata\RaceItUp` |
| macOS | `~/Library/Application Support/Godot/app_userdata/RaceItUp` |
| Linux | `~/.local/share/godot/app_userdata/RaceItUp` by default |

The updater fetches a signed release description from GitHub and checks the package size and SHA-256 digest before running the installer. Scores and personal artwork stay local. The optional built-in posters are bundled with the game. They contain no tracking, web views or clickable links.

## Roadside posters

Roadside ads start **off**. Before driving, open **Settings → Posters → Add pictures**. Choose up to ten local JPG, PNG or WebP images, each up to 10 MB and 8192 pixels per side. The game fits the image inside the sign without stretching it. Your original stays where it is. A local JPEG copy, at most 1200 pixels on its longest side, goes in `Data/Posters`. Select a thumbnail to remove its copy.

GhostKeys, VAOS, SMART, Progressive Prateek, LinkedIn and Rasiktube are optional posters. Toggle each separately. These do not use your ten picture slots. Turn them off and remove your local copies for roads without advertising.

![Local poster gallery and optional designs](docs/posters.png)

## Random Free Roam

In **Settings → Random Free Roam speed**, choose **90, 120 or 150 km/h**. The game saves your choice and uses it for every draw. The default is 90 km/h. These are the normal speeds for Levels 1–3, with the same traffic and Nitrox rules. **Maximum speed** still limits the car, even with Nitrox.

Choose **Random Free Roam** on the home screen. The two cards shuffle rapidly for five seconds with a soft paper sound on each change. They slow down, settle on a saved car and camera, then slide together. Reduced motion slows the shuffle. The effects volume controls the sound. The drive begins as soon as they meet. Hold W or Up to move, or use Assisted cruise. Back or Escape cancels the draw before launch.

The car card shows your actual garage design. The view card illustrates the camera angle with a sample car on Sunny Coast. The game also draws a route and a starting point in the ten-minute day. The sky changes continuously from that point. This ride leaves your normal garage selection, preferred camera, difficulty and regular world clock alone. It can earn Free Roam records.

![The two selected cards joining before the drive](docs/random-free-roam.png)

## Playing

| Action | Keys |
| --- | --- |
| Drive forward | W or Up |
| Steer | A and D or Left and Right |
| Brake and then reverse | Hold S or Down |
| Hard brake | Space |
| Nitrox | Hold either Shift together with W or Up |
| Headlights, horn | L, H |
| Chase, Cockpit, Bonnet, Bumper, Far Chase | V cycles views |
| Show or hide the rearview mirror | M during a drive or in the pause menu. The game remembers your choice. |
| Pause, back | Escape |

Nitrox builds over 1.5 seconds and adds 60 km/h at each level’s top speed. Releasing Shift stops consumption immediately. Extra speed eases away over up to 1.2 seconds after release or depletion. The tank uses 20 percentage points per second and refills by 5 per second while driving forward without boost. Release and press again after emptying the tank. A user speed limit or traffic assistance may reduce the effect. Earlier unrestricted defaults migrate to Full speed. Manually selected limits carry over.

![Live rear camera and driving controls on Sunny Coast](docs/sunny-coast.png)

- Each tier has seven maps. Earn each stamp once to unlock the next tier. Repeat any unlocked drive.
- The progress strip follows your position on the course. Reversing moves you away from the line. The finish time includes stops, reverse travel and recovery. Pausing freezes the clocks. When health reaches zero, repairs take two seconds followed by two seconds of countdown. Skip dismisses the picture only. Protection lasts five seconds from Go. A countdown and a low-contrast, 15 Hz paint effect indicate protection. Reduced motion keeps the glow steady.
- The sky cycles through dawn, day, dusk and night every ten minutes of active simulation. Regular drives share a persistent clock. Each new Random Free Roam draw gets its own clock.
- Earn one point per full metre of race progress or forward travel in Free Roam, plus 50 points per near miss. Pause to see your score and peak speed.
- The trophy opens local records. Campaign records require a finish. Exit Free Roam through the pause menu to save its statistics. Compare similar runs by route, tier, lap distance and driving assistance. Existing timed records stay separate and previous stamps carry over.
- **My car** lists nine local vehicles by body style. Drag or press Left and Right to rotate. Click a part or choose one in Paint. In Vinyl, pick a panel and add up to two layers. Use Done and confirm to save. Use the sound icon to mute or Settings for separate music and effects levels.

### Collectibles

Open the **trophy** on Home, then choose **Collection**. Select a card to see it up close and learn where to find it. Each driver has ten cards. Eight show the best pickup count for each route, one shows the best World Tour star count, and one celebrates a personal best in a completed race. Only saved drives count. Earlier records without pickup or star counts will fill in as you drive. Clearing personal records also clears card progress.

The 640 × 640 artwork is rendered offline with Blender Cycles. Run `python3 scripts/blender/collectibles.py` with Python 3.13 and `bpy==5.2.6` to rebuild it. The game uses camera-facing images with mipmaps on the road and a foil effect in the collection.

Look below health for your score and pickup count. Each 100 m of road has one collectible, for **10 per kilometre**. Six appear in your lanes and four in oncoming lanes, in random order. World Tour shortcuts keep globes in the centre. Drive through one for **100 points**. Gold diamonds on the minimap mark nearby items.

Collect shells on Sunny Coast, apples in Orchard Hills, trees in Pine Valley, prisms in Rainbow Town, snowflakes on Snowcap Pass, wrapped toffees on Candy Circuit and miniature cars in Car World. World Tour adds globes alongside its separate star challenge. Reduced motion keeps the collectibles still.

![The Vinyl picker with a lightning bolt on the front door](docs/garage-vinyl.png)

## Graphics and responsiveness

![The six-speed cockpit on Rainbow Town](docs/cockpit.png)

Open **Settings → Graphics & voice** to see the renderer's device and active quality. Auto is the default. The driver picks the GPU. RaceItUp uses that device through Godot's compatibility renderer and adapts quality from measured frames. You can also select a preset manually. The game still requires a working graphics driver.

| Setting | 3D resolution per axis | Edge smoothing | Shadows | Rear mirror target |
| --- | --- | --- | --- | --- |
| High | 100% | 4× MSAA | 4096 atlas, 60 m | 60 fps |
| Balanced | 85% | 2× MSAA | 2048 atlas, 32 m | 30 fps |
| Low | 63% | Off | Contact shading | 20 fps |

Auto starts known software adapters on Low and several integrated graphics families on Balanced. Other devices start on High. Two consecutive two-second intervals under 48 fps reduce quality during a drive. Auto can raise an initial Balanced setting after ten seconds at 58 fps or better. It avoids retrying a failed tier until a new drive. The mirror cannot exceed the main frame rate. UI stays at the display resolution.

**Motion blur** is a speed-sensitive radial shader with a steering bias. It keeps the central road and the screen controls sharp. Low quality or Reduced motion turns it off. Reduced motion also disables camera zoom. Effects are visual only. The simulation still measures 60 ticks per second. Choose **Drive → Free Roam → Level 5** to try a faster run without unlocking the campaign. With **Maximum speed → Full speed**, Champion reaches 210 km/h or 270 km/h with Nitrox.

![Early morning light](docs/dawn.png)

### Vehicle branding

Every player vehicle and traffic car displays the supplied Progressive Prateek logo on the front and back. The steering wheel uses the same logo. Your rear bumper carries a fixed **CITZ. OF INDIA** plate. Traffic cars have matching front and rear plates with a randomly chosen Indian city above a six-digit number. Garage edits, clearing personal art and resetting a car leave both markings intact. Rear bumper stickers sit beside the plate.

![Progressive Prateek and the fixed bumper plate](docs/bumper.png)

### Editing and assists

- Open **My car → Paint** and choose a colour. The [tick shows the selected swatch](docs/garage-paint.png). In **Vinyl**, choose a panel and select one of 20 symbols or race numbers 01–12. Choose **Upload** to use your own picture. Upload supports PNG, JPEG and WebP up to 5 MiB and 4096 pixels per side. Full restores the original crop. Zoom and directional controls move the crop. Toggle background removes colours close to the top-left pixel. Use confirms a local copy up to 384 pixels per side.
- Choose **Vinyl** to edit two layers per panel. The minibus has a short nose and shows a sill in Bonnet view. Use Move to roof to relocate a bonnet sticker. Clear artwork removes the current slot's stickers and any saved side-window logo after confirmation. Undo is available until you save.
- Use **Auto slow** for additional braking help on higher levels. The introductory tiers always enable it. A fresh boost press is required after a respawn. Hold forward to drive as soon as the repair countdown ends.

## Build from source

Install Git and clone this public repository. The setup scripts fetch the [FMOD extension archive](https://github.com/utopia-rise/fmod-gdextension/releases/tag/6.0.1-4.4.0) and verify its pinned SHA-256. First setup also downloads a pinned Godot editor and, when building, its export templates. The scripts check them against [SHA512SUMS](scripts/SHA512SUMS). Allow several GB of free space.

```sh
git clone https://github.com/indipranisha/RaceItUp.git
cd RaceItUp
```

**macOS and Linux** require Bash, curl, unzip, awk and shasum or sha512sum. Run one of these commands from the checkout.

```sh
./scripts/setup.sh run       # Play the source version
./scripts/setup.sh test      # Run simulation tests
./scripts/setup.sh verify    # Run the graphical test
./scripts/setup.sh build     # Export the current OS into dist/
./scripts/setup.sh install   # Install for the current user
```

**Windows** uses PowerShell. To build Setup from source, install NSIS 3 with Modern UI and put makensis.exe in PATH or its default Program Files (x86) directory. Running and testing the source do not need NSIS.

```powershell
.\scripts\setup.ps1 run
.\scripts\setup.ps1 test
.\scripts\setup.ps1 build
.\scripts\setup.ps1 install
```

Open `game/project.godot` in Godot 4.4.1 to edit the project. See [release packaging](docs/RELEASING.md) for creating packages, verifying them and signing an update feed. Build artifacts are attached to [GitHub Releases](https://github.com/indipranisha/RaceItUp/releases).


## Performance checks

For computer-race balance tests, the [hybrid test runner](tests/hybrid/README.md) shares GPU calculations across headless CPU workers. Run `python3 tests/hybrid/run.py --samples 1 --workers 2 --compare` to compare 24 races with the CPU reference on a compute-capable desktop.

Use the downloaded editor for a local 1080p rendering benchmark. For example, from the repository root on macOS run the following.

```sh
.tools/Godot.app/Contents/MacOS/Godot --path game --script ../tests/benchmark.gd -- --preset=0
```

Presets 0 through 3 select Auto, Low, Balanced or High. The benchmark uses traffic on Rainbow Town at night. Append `--tour` for World Tour, `--candy` for Candy Circuit or `--park` for Car World. Use `--map=4` for Snowcap Pass. The separate simulation and interactive checks are described in [development status](docs/STATUS.md). To refresh the route and camera cards after editing scenery, run the same editor with `--path game --script ../scripts/route_previews.gd`, then import the project again.

## Source and credits

- [Current priorities](docs/SCOPE-1.3-AUDIT.md#current-priorities) track pending work and acceptance checks. See the [original scope v1.3](RaceItUp-Scope.md) and [development status](docs/STATUS.md) for background and test results.
- [Simulation](game/src/run.gd), [world](game/src/world.gd), [car](game/src/car.gd), [garage](game/src/garage.gd), [menus](game/src/main.gd) and [save data](game/src/profile.gd) are separate scripts. Physics runs at 60 steps per second.
- The [editable soundtrack register and synthesizer](game/src/sound.gd) contain 20 original procedural pieces under CC0 1.0. The SONGS array defines each title, tempo, key offset and phrase. The mixer combines synthesis with original [driving effects](game/assets/driving) made with OpenAI Sound and edited for the game. The game plays them offline.
- Made with FMOD Studio by Firelight Technologies Pty Ltd. The native runtime uses [separate FMOD terms](https://www.fmod.com/licensing). See the [binding licence](game/assets/FMOD-Bindings.txt). The mixer writes generated WAVs under `Data/Sound`. Godot handles playback when the extension is unavailable.
- Game engine and bundled notices are in [Godot license](game/assets/Godot-License.txt) and [third-party notices](game/assets/Godot-ThirdParty.txt). Fonts are [Nunito](game/assets/Nunito-License.txt) and [Russo One](game/assets/Russo-License.txt).
- The Progressive Prateek logo and the portrait of Prateek Dubey were supplied for this game. CC0 notices for other assets do not cover these two files. Names and trademarks belong to their respective owners.
- The [asset register](game/assets/Scenery.txt) lists [Mint vehicle models](https://mint.gg/free-realistic-3d-car-models) and [Poly Haven environments and props](https://polyhaven.com/license) under CC0. The nine body meshes, Blender wheel assemblies, adapted materials and scenery ship locally. Godot constructs cockpit components, trees and road sections.

### Working on the models

For the 0.9.5 driver, seats, helmet and wheels, run `python scripts/blender/pilot.py` with bpy 5.2.6 before rebuilding the bodies. Keep the GLB import settings in `game/assets/coachwork`. The [Godot import script](game/src/import_fittings.gd) combines each wheel and driver into one surface with per-vertex colour and material values.

Nine editable Blender assemblies and their processed shells are in [art/coachwork](art/coachwork). Run `python scripts/blender/specials.py` with Blender bpy to regenerate the GT, open-wheel, Scala and Creta bodies. For only the two [road car bodies](scripts/blender/touring.py), run `python scripts/blender/specials.py --road-only`, then run Godot with `--headless --path game --script ../scripts/bake_models.gd -- --cars --road-only`. To regenerate the other five from the original meshes, use a Python environment with Blender bpy 5.2.6 and run `python scripts/blender/models.py`. This replaces the generated files, including the .blend files. Back up manual edits first. Run `python scripts/blender/landmarks.py` for the World Tour miniatures and reimport the project. The game loads preprocessed Godot meshes including levels of detail. No art preparation is needed for setup or play. After changing the geometry, run the Godot 4.4.1 editor with `--headless --path game --script ../scripts/bake_models.gd`. To re-extract a vehicle from its matching original source GLB first, use [prepare_vehicle.py](scripts/prepare_vehicle.py) as described in its header. Recheck the measured dimensions, wheel positions and paint masks when changing a mesh.

The [desktop workflow](.github/workflows/desktop.yml) builds each native edition, writes a disposable test save and checks it after reinstall. To check route reuse, seeded traffic and interrupted saves locally, run the editor with `--headless --path game --script ../tests/endurance.gd`.

For night-time camera and steering coverage, run the editor with `--path game --script ../tests/vehicle_matrix.gd`. Add `-- --snapshots` to write each frame to the application's data directory. The test uses temporary car data. The separate [drive test](tests/drive_smoke.gd) requires an isolated home directory containing `qa-home`, with `RACEITUP_QA_HOME` pointing to that directory. It refuses to use an ordinary player profile.
