# Verification — One Last Light, ten-level campaign

Branch `feature/ten-level-campaign`, based on `origin/main` at `7ad8ba4`. Everything below was run on **Windows 11** with the official Godot **4.7.2 Standard** console build (`4.7.2.stable.official.ed1daf0bf`): headless for the suites, in a real window for the rendered review, and as a single-threaded **Web export** in the Claude desktop app's built-in Chromium browser. It was not run on macOS or Linux, in Firefox or Safari, or at display sizes other than 1152 × 648.

## Reproduce

From the project directory, with `godot` replaced by your Godot 4.7.2 console executable (on Windows, prefix a quoted path with the PowerShell invocation operator `&`):

```sh
godot --headless --path . --editor --import
godot --headless --path . --quit-after 60
godot --headless --path . --fixed-fps 60 --script res://tests/runtime_suite.gd
godot --headless --path . --fixed-fps 60 --script res://tests/tutorial_suite.gd
godot --headless --path . --fixed-fps 60 --script res://tests/intro_suite.gd
godot --headless --path . --fixed-fps 60 --script res://tests/hud_suite.gd
godot --headless --path . --fixed-fps 60 --script res://tests/progression_suite.gd
godot --headless --path . --fixed-fps 60 --script res://tests/expansion_suite.gd
godot --headless --path . --fixed-fps 60 --script res://tests/balance_suite.gd
```

Each suite prints `NAME SUITE: n/n checks passed` and exits non-zero on any failure. `balance_suite.gd -- 7` plays only Level 7. `tests/tools/plan_report.gd` (route lengths and suggested budgets) and `tests/tools/capture_screens.gd` (renders the expansion's key screens to PNG in a real window: `godot --path . --fixed-fps 60 --script res://tests/tools/capture_screens.gd -- <folder>`) are authoring aids, not tests.

## Results (final run)

| Run | Before this work | Now | Time |
| --- | ---: | ---: | ---: |
| `--editor --import`, `--quit-after 60` startup | exit 0 | exit 0, no script or resource errors or warnings | — |
| `runtime_suite.gd` | 76/76 | 76/76 | 1 s |
| `tutorial_suite.gd` | 79/79 | 79/79 | 1 s |
| `intro_suite.gd` | 127/127 | 127/127 | <1 s |
| `hud_suite.gd` | 86/86 | 111/111 | 2 s |
| `progression_suite.gd` | 150/150 | 252/252 | 10 s |
| `expansion_suite.gd` (new) | — | 114/114 | 53 s |
| `balance_suite.gd` | 298/298 | 728/728 | 85 s |
| **Total** | 816 | **1487** | |

The "before" column was measured on `origin/main` at the start of this work. (The previous TESTING.md listed older counts from an earlier branch; they no longer matched the code.) Runtime and intro needed no changes, so their behaviour for Levels 1–5 is untouched. The suites run headless; the two suites that click real buttons press them by emitting `pressed` in that mode.

### What changed in the existing suites (nothing was deleted or weakened)

| Suite | Change |
| --- | --- |
| tutorial | "5 levels" → "10 levels". After Level 1 the SHOP button must be shown but **disabled** ("OPENS AFTER LEVEL 2") and pressing it must open nothing — this replaces "the shop opens and the Extra Seat is LOCKED", because the shop now opens with Level 3 by design. |
| hud | Hearts per level, their placement, the progress bar and the boat-arrival timing are now checked for all ten levels (+25 checks). |
| progression | Ten levels, survivor counts and lives; reward scale, night/flares/title card only in 6–10, finale only in 10; new unlock levels; random-layout rules for all ten levels with each level's own spacing and the last signal's dormant state; the shop is closed after Level 1, opens with an announcement after Level 2, and a replay of Level 2 announces nothing; Faster Engine buyable after Level 3, Oxygen Boost locked until Level 5; ten cards in two rows of five, Level 10 locked, the map's shop closed at the start, "Stars: x / 30"; a full perfect campaign through Level 10 plays the finale, then "ALL TEN LEVELS COMPLETE", 30/30 stars and 2500 points. |
| balance | Ten levels, upgrade states reachable under the new unlock schedule (Extra Seat from 3, engine from 4, Turbo, Third Seat, dinghy), the last signal, dinghy-assisted runs, and the priority check (below). The planner keeps its exhaustive search for up to six survivors (Levels 1–6, identical results); with seven or eight it uses a local search from "least air first" and "nearest first". |

### Expansion suite (`tests/expansion_suite.gd`, 114 checks)

| Area | What it checks |
| --- | --- |
| Levels 1–5 preserved | For each of Levels 1–5 and two layout seeds, the random positions and air budgets are **identical** to those produced by the original five-level code (golden values recorded from `origin/main` in a separate worktree). Levels 1–5 keep the full 660 px beam, no darkness and default layout rules. |
| Layouts 6–10 | 30 of 30 seeds place every survivor of Levels 6–10 without falling back to the level file; every spot keeps clearance, edge, harbor, lighthouse and per-level spacing rules; the "least air first, one per trip" beginner plan keeps 40% of everyone's air; Level 9's survivors come in groups. |
| Night | Level 6 beam 422 px, 532 px with the Brighter Lighthouse (reaches the far corner, which the plain night beam does not); Level 8's darkness ramps 0.15 → 0.525 at 50 s → 0.9 and stays; the water is drawn as dark as the level; a retry restores the evening light. |
| Flares | Level 7 flares every 4 s for unlit survivors and none once lit; Level 6 only beyond the beam (every 10 s); none in Levels 1–5. |
| Last signal | Dormant at the start, not pickable, uses no air, not on the bar (7 shown, 5 needed); goes up only when nobody else is in the water — also after two losses; banner; air fitted to the trip from the boat; bar grows to 8/6; losing it as the third life fails; a retry makes it dormant again; rescuing all eight wins the campaign. |
| Rescue Dinghy | Hidden and refused when not owned; docked in the harbor when owned; refuses unlit survivors and survivors beyond 480 px; a click on a lit survivor in reach sends it; one trip at a time; measured speed ≈ 70 px/s; frozen by pause; picks up (counted as aboard), delivers (one delivery); returns empty if the boat got there first; a pickup in the red costs the third star; a retry docks it again. |
| Shop progression | Every first win of Levels 2–9 announces exactly one new item (Level 2: "SHOP UNLOCKED!", later "NEW IN THE SHOP"); winning Level 1 does not open the shop; the map's SHOP opens the shop, buying works there and BACK returns to the map; no shopping during the countdown, the level or on GAME LOST; the map shop opens again afterwards. |
| Upgrades | Turbo, Third Seat and Lens need their first phase; each of the eight items can be bought once and never twice; together they cost 3000; effects: 3 seats, +36% speed, light level 2, dinghy, boost; Level 10 at full dark keeps a 484 px beam with the Lens (264 without); upgrades carry into every level and retry. |
| Rewards | Level 6 at 1 star pays 75 and unlocks the dinghy; improving to 3 stars pays only +225; a replay announces nothing; the same stars again pay nothing (no farming). |
| Presentation | Level 1 keeps its plain countdown; Level 6's title card shows during the countdown, stays briefly after GO and fades; Level 5's results tease Level 6 and continue to it (Level 5 is no longer the end); Levels 1–4 have no teaser; the dinghy gets its own upgrade moment. |
| Map and finale | The ten-card map and the summary fit inside 1152 × 648 (map panel 912 × 534 at (120, 57)); Level 10 is tagged FINALE; the finale starts after the last delivery with no leftover banner, sweeps the beam, lifts the night, brings the dawn and opens the summary after five seconds; the summary has ten star badges and "Perfect levels: 10 of 10 · A flawless campaign!"; Restart Campaign clears the dawn and the progress. |

### Balance (`tests/balance_suite.gd`, 728 checks)

A bot steers the real boat with the movement keys (eight-way, held like a keyboard) along rock-free routes, aims the beam, presses E and unloads. Every run must deliver everyone, keep at least 8 s of air at every pickup and earn three stars. Five seeded layouts with no upgrades per level, plus one layout per reachable upgrade state:

| Level | Boat | Runs | Elapsed (s) | Tightest air at a pickup (s) |
| ---: | --- | ---: | ---: | ---: |
| 1 | no upgrades | 5 | 40–53 | 101.6–104.7 |
| 2 | no upgrades | 5 | 54–60 | 18.0–21.6 |
| 3 | no upgrades | 5 | 69–84 | 15.5–21.4 |
| 3 | Extra Seat | 1 | 45 | 20.9 |
| 4 | no upgrades | 5 | 73–82 | 20.3–23.0 |
| 4 | Extra Seat / Faster Engine / both | 3 | 54–67 | 23.0–23.8 |
| 5 | no upgrades | 5 | 89–100 | 15.5–28.6 |
| 5 | Faster Engine / Extra Seat / both | 3 | 54–86 | 27.9–28.8 |
| 6 | no upgrades | 5 | 93–103 | 20.0–28.0 |
| 6 | Extra Seat / Extra Seat and Faster Engine | 2 | 57–59 | 27.6–28.0 |
| 7 | no upgrades | 5 | 110–118 | 16.6–22.7 |
| 7 | Dinghy only / Seat, Engine and Dinghy | 2 | 78–110 | 22.6–23.1 |
| 8 | no upgrades | 5 | 111–116 | 18.4–20.7 |
| 8 | Turbo only / Seat and Turbo | 2 | 96–104 | 20.1–20.7 |
| 9 | no upgrades | 5 | 138–158 | 22.5–25.9 |
| 9 | Third Seat / Third Seat and Turbo / Seat and Engine with Dinghy | 3 | 90–104 | 21.9–23.9 |
| 10 | no upgrades | 5 | 126–142 | 19.8–22.8 |
| 10 | every boat upgrade / Seat and Engine | 2 | 92–108 | 19.5–23.5 |

Numbers vary by about ±2 s between runs (frame timing of the steering bot). The bot plans for the largest share of air left, not for speed, so upgraded runs are shorter but do not show larger reserves. Every level is therefore solvable with three stars and no purchase.

**Priority decisions.** For every no-upgrade run of Levels 6–10 the suite also replays the Levels 1–5 habit, "nearest first, one per trip". It must cost a star (someone picked up in the red, or drowned) in at least 2 of the 5 layouts. Result: Level 6 2/5 (the gentle introduction to the new air order), Level 7 5/5, Level 8 5/5, Level 9 5/5, Level 10 4/5. In many layouts nearest-first would let someone drown outright (the worst pickup arrives after their air ran out), while the best order leaves about 65% in the planner's model.

### Mutation checks

Each row is a deliberate one-line break of the game, applied by a throwaway script and reverted afterwards; at least one suite must fail.

| Break | Result |
| --- | --- |
| Shop opens after Level 1 (`SHOP_UNLOCK_LEVEL` 2) | progression fails (7). The expansion suite first **survived** this one; checks for "winning Level 1 does not open the shop" and "SHOP UNLOCKED! after Level 2" were added, and on a re-run it fails (2) too |
| Dinghy ignores its range | expansion fails (1) |
| Dinghy delivery not counted | expansion fails (2) |
| Replays pay full points again | expansion fails (2), progression fails (8) |
| Levels 6–10 rewards not scaled | expansion fails (3), progression fails (1) |
| Levels 1–5 layout spacing drifts 170 → 171 px | expansion fails (1: the golden layouts) |
| Last signal never goes up | expansion fails (10) |
| Night does not shorten the beam | expansion fails (4) |
| Urgent air not raised for the trip | expansion fails (5) |
| Shop open during the countdown | expansion fails (1) |
| Level 10 skips the finale | expansion fails (3), progression fails (1) |

## Rendered review (real window, 1152 × 648)

Captured with `tests/tools/capture_screens.gd` and inspected: the level map at the start (ten cards in two rows, SHOP "opens after Level 2") and after a campaign; the Level 2 results with **SHOP UNLOCKED!**; the shop after Level 2 (Extra Seat "NEW · Ready to buy", the rest locked with their levels, "Upgrades are optional"); Level 5's results with the Level 6 teaser; Level 6's countdown with its title card and the darker water; Level 6 in play; Level 7 with flares and the dinghy under way; Level 10's last signal (banner, bar 7/8, the flare); the dawn finale; the campaign summary. The review found and led to fixes for two real problems: the last-signal banner stayed on screen over the finale, and the last flare's final frame stayed drawn after the round ended. It also led to the title card being shortened and made see-through once play starts, because it could sit over survivors near the bottom of the chart.

## Web export

`godot --headless --path . --export-release "Web" <folder>/index.html` with the project's Web preset (single-threaded) and the installed 4.7.2 templates: exit 0. Served locally and opened in the desktop app's built-in Chromium: the ten-level map, the briefing, the countdown, mouse aiming and Level 1 gameplay ran with **no console errors**. Levels 6–10, the shop flow and the finale were **not** played in the browser; they use only the same drawing primitives and nodes as the rest of the game, but that is an inference, not a test.

## Known limitations and open risks

1. **No human has played Levels 6–10 yet.** The bot knows every position in advance. In the dark levels a person must first find survivors (beam, flares, the boat's 64 px lantern). The air budgets allow 2–3 s of extra search per trip on top of the 3.5 s hesitation, but whether that is enough — especially in Level 8 as the beam shrinks and Level 10 at full dark without light upgrades — needs playtesting.
2. **Level 9 with one seat is long** (about 140–160 s for the bot). It is meant to make the Third Seat attractive, but it may feel slow.
3. **The last signal is a surprise** (not on the bar or the map card before it goes up). Some players may feel the level "moved the goalposts"; the banner and its fitted air are meant to keep it fair.
4. **The economy allows 2500 of the 3000 points' worth of items**, so a player cannot own everything without improving old ratings. This is intentional but untested with players.
5. **The planner for seven or eight survivors is a local search**, so the balance suite proves "a good order exists", not "the best order".
6. **Unchanged from before:** no disk save (progress lives for the session), no audio, rocks do not block the beam, only 1152 × 648 was checked, and the Windows desktop export was not built in this run.
7. The level-map cards were made slightly more compact (smaller number, star row and button) to fit ten; Levels 1–5's cards therefore look a little different from the five-level version.

## Remaining human playtests

1. Levels 6–10 with a fresh campaign and no upgrades: time to find survivors in the dark, whether flares are noticed and understood, and how many stars a first attempt earns.
2. Whether the "least air first" rule of Levels 6–10 is understood without explanation (the Level 7 title card says it; nothing else does).
3. The Rescue Dinghy: is "click a lit survivor inside the orange ring" discoverable from the upgrade moment and the hover hint? Is it worth 600 points?
4. The shop announcement after Level 2 and the NEW IN THE SHOP panels: noticed, motivating, or noise?
5. The Level 10 last signal and the dawn finale: does it land emotionally, and is the five-second finale the right length?
6. A Windows desktop session on a real GPU, and a full Web playthrough in Chrome, Firefox and Safari.
