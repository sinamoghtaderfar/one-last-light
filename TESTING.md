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
godot --headless --path . --fixed-fps 60 --script res://tests/shop_tour_suite.gd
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
| `progression_suite.gd` | 150/150 | 253/253 | 10 s |
| `expansion_suite.gd` (new) | — | 115/115 | 53 s |
| `shop_tour_suite.gd` (new) | — | 63/63 | 1 s |
| `balance_suite.gd` | 298/298 | 728/728 | 88 s |
| **Total** | 816 | **1552** | |

The "before" column was measured on `origin/main` at the start of this work. (The previous TESTING.md listed older counts from an earlier branch; they no longer matched the code.) Runtime and intro needed no changes, so their behaviour for Levels 1–5 is untouched. The suites run headless. The older suites press buttons by emitting `pressed`; the shop tour suite also pushes real mouse clicks and key actions through the viewport (see below). This run was made after the shop tour work: the counts are the same as before it except progression (+1), expansion (+1) and the new shop tour suite.

### What changed in the existing suites (nothing was deleted or weakened)

| Suite | Change |
| --- | --- |
| tutorial | "5 levels" → "10 levels". After Level 1 the SHOP button must be shown but **disabled** ("OPENS AFTER LEVEL 2") and pressing it must open nothing — this replaces "the shop opens and the Extra Seat is LOCKED", because the shop now opens with Level 3 by design. |
| hud | Hearts per level, their placement, the progress bar and the boat-arrival timing are now checked for all ten levels (+25 checks). |
| progression | Ten levels, survivor counts and lives; reward scale, night/flares/title card only in 6–10, finale only in 10; new unlock levels; random-layout rules for all ten levels with each level's own spacing and the last signal's dormant state; the shop is closed after Level 1, opens with an announcement after Level 2, and a replay of Level 2 announces nothing; Faster Engine buyable after Level 3, Oxygen Boost locked until Level 5; ten cards in two rows of five, Level 10 locked, the map's shop closed at the start, "Stars: x / 30"; a full perfect campaign through Level 10 plays the finale, then "ALL TEN LEVELS COMPLETE", 30/30 stars and 2500 points. |
| progression, expansion (shop tour) | The first shop visit now opens with the guided tour. Progression checks the new SHOP UNLOCKED! line ("Extra Seat available — 300 LP" instead of "Extra Seat (300)"), that the first visit starts the tour (+1), and presses SKIP before BACK. Expansion checks that a first visit from the map starts the tour (+1) and goes through NEXT and GOT IT before buying there. Every earlier check is still there. |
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

### Shop tour suite (`tests/shop_tour_suite.gd`, 63 checks)

Clicks are real `InputEventMouseButton` press/release pairs pushed through the viewport at each button's centre, so the overlay has to block them the way it blocks a player; Enter and Esc are pushed as `ui_accept` / `ui_cancel` actions. The suite counts its own sections, so a script error that aborts one shows up as a failure instead of silently skipping the rest of its checks.

| Area | What it checks |
| --- | --- |
| SHOP UNLOCKED! | After the first win of Level 2: the title, "Upgrade your boat with Light Points!", "Extra Seat available — 300 LP"; exactly three labels, the longest 36 characters; the old sentences are gone; SHOP, LEVELS and CONTINUE TO LEVEL 3 are there and SHOP is focused; the panel starts invisible, is part-way in at 0.2 s and fully in by 0.87 s; the results screen fits on 1152 × 648; inside the panel nothing overlaps or spills out; the panel does not overlap the buttons. |
| Step 1 | The first visit (from the results screen) starts the tour and marks it seen; the overlay dims and blocks (`MOUSE_FILTER_STOP`); the spotlight is on the balance and hugs it (194 px wide); "These are your Light Points!" with NEXT, SKIP and "1 / 2"; the tooltip fades in, stays on screen and does not cover its target; real clicks on BUY and BACK, and their `pressed` signals, do nothing; shop buttons are out of the focus chain and NEXT has the focus. |
| Step 2 | A real click on NEXT moves the spotlight to the Extra Seat, gliding (not jumping) and settling around the card; "Buy an extra seat to rescue two people at once!" with GOT IT and "2 / 2"; no note with 400 points; the tooltip is on screen and beside the card; BUY still cannot be clicked through. |
| Step 3 and buying | A real click on GOT IT removes the overlay and the tooltip (faded out within 20 frames); the highlight stays on the Extra Seat; BUY has the focus and BACK is reachable; a real click on BUY buys it (300 LP, two seats) and ends the tour; "EXTRA SEAT UNLOCKED!" pops in on screen and is gone after about two seconds; the usual purchase line is shown; BACK returns to the results; reopening shows no tour and focuses BACK. |
| Skip, keys, leaving | SKIP ends the tour at once without the highlight step, the shop then works and the tour does not come back; Enter presses NEXT (never a shop button); Esc skips and stays in the shop; Esc afterwards does nothing; BACK in step 3 leaves without buying, the tour does not return, and Level 3 can be played without the upgrade. |
| Map, points, replay, restart | A first visit from the map starts the tour; with 100 points step 2 adds "It costs 300 LP. Win more stars to earn the rest.", BUY stays grey and BACK gets the focus; a replay of Level 2 announces nothing and shows no tour; RESTART CAMPAIGN clears `shop_tour_seen` and the next first visit shows the tour again. |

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

Shop tour breaks, each run against `shop_tour_suite.gd` only:

| Break | Result |
| --- | --- |
| No purchase guard while a tooltip is up | fails (2; the rest of that section then aborts: 41/43) |
| Overlay never blocks the mouse (the purchase guard still refuses) | fails (1) |
| RESTART CAMPAIGN does not reset the tour | fails (2) |
| Tour never marked as seen (shown on every visit) | fails (6) |
| Shop buttons keep keyboard focus behind the tooltip | fails (1) |
| BACK not blocked while a tooltip is up | fails (2; that section then aborts: 41/43) |
| Esc does not skip | fails (1) |
| The old long SHOP UNLOCKED! sentence is back | fails (3) |
| Buying in step 3 does not end the tour | fails (1) |

## Rendered review (real window, 1152 × 648)

Captured with `tests/tools/capture_screens.gd` and inspected: the level map at the start (ten cards in two rows, SHOP "opens after Level 2") and after a campaign; the Level 2 results with **SHOP UNLOCKED!**; the shop after Level 2 (Extra Seat "NEW · Ready to buy", the rest locked with their levels, "Upgrades are optional"); Level 5's results with the Level 6 teaser; Level 6's countdown with its title card and the darker water; Level 6 in play; Level 7 with flares and the dinghy under way; Level 10's last signal (banner, bar 7/8, the flare); the dawn finale; the campaign summary. After the shop tour work the same tool also captured the Level 2 results with the new compact panel (after its fade-in), each tour step (balance spotlight, Extra Seat spotlight, the highlight-only step), the purchase stamp, and step 2 with too few points. That review moved the tooltips beside their targets (under the balance, the first version's pointer cut through the "Upgrades are optional" line; under the Extra Seat, it covered the second row of cards), lightened the dim, and turned the purchase label into a stamp on its own plate because the sparks crossed its letters. Writing the suite found one real bug: the step 2 tooltip was added while the step 1 tooltip was still fading out under the same node name, so Godot renamed the new one. The ten-level review found and led to fixes for two real problems: the last-signal banner stayed on screen over the finale, and the last flare's final frame stayed drawn after the round ended. It also led to the title card being shortened and made see-through once play starts, because it could sit over survivors near the bottom of the chart.

## Web export

`godot --headless --path . --export-release "Web" <folder>/index.html` with the project's Web preset (single-threaded) and the installed 4.7.2 templates: exit 0. Served locally and opened in the desktop app's built-in Chromium: the ten-level map, the briefing, the countdown, mouse aiming and Level 1 gameplay ran with **no console errors**. Levels 6–10 and the finale were **not** played in the browser; they use only the same drawing primitives and nodes as the rest of the game, but that is an inference, not a test.

**Shop tour in the browser.** The real project exported cleanly again after the tour work (exit 0). Reaching the shop in a browser means winning Levels 1 and 2, which the browser tool cannot play (steering needs held keys). So a throwaway copy of the project, identical except for three lines in `_ready` that mark Levels 1–2 as won with 400 points, was exported the same way and served locally. In the built-in Chromium, with real mouse clicks: the map's SHOP opened the tour; clicks on BUY and BACK behind the overlay did nothing (still 400 points, still step 1); NEXT and GOT IT worked; BUY bought the Extra Seat (100 points left, two seats on the HUD) with the celebration; BACK and reopening showed no tour; after a reload, SKIP ended the tour with nothing bought. The console showed only Godot's start-up lines, no errors. The copy was not committed. The Level 2 results panel was checked in the desktop window, not in the browser.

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
4. The shop announcement after Level 2, the first-visit shop tour and the NEW IN THE SHOP panels: noticed and understood without reading? Is the tour short enough, and is SKIP easy to find for players who do not want it?
5. The Level 10 last signal and the dawn finale: does it land emotionally, and is the five-second finale the right length?
6. A Windows desktop session on a real GPU, and a full Web playthrough in Chrome, Firefox and Safari.
