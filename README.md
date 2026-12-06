# One Last Light — ten-level campaign

A playable 2D rescue strategy game for Game Production and Management, WS 2026/27, in ten levels. You steer one boat while aiming the central lighthouse with the mouse. Find the survivors, carry them to the harbor before their oxygen runs out, earn up to three stars per level, and spend the Light Points they pay in the shop. Levels 1–5 teach the game and are unchanged from the five-level version; Levels 6–10 take it into the night and end with a finale.

## Open and play

1. Open this checkout on `feature/ten-level-campaign`, or extract the editable source archive.
2. In Godot **4.7.2 Standard**, import `project.godot` and press **F5**.
3. The game opens on the **level map**. Choose Level 1, read the three-line mission briefing (shown the first time only), then select **Launch Rescue**. Nothing moves until you do.
4. A 3 → 2 → 1 countdown plays over the live scene while the red-and-white lifeboat sails in from above the chart to the harbor on the right and the lighthouse beam points at the harbor. Controls and oxygen switch on together when the countdown ends. Every level, replay and campaign restart begins with the same countdown. In Levels 1 to 3 the countdown plays with the lighthouse only, and the boat sails in 5 seconds after the player first moves the mouse (see below). In Levels 6 to 10 a title card with the level's name and opening line sits under the countdown and fades out about three seconds after GO.

The project uses GDScript, the Compatibility renderer and Godot's drawing primitives. The base viewport is 1152 × 648. All game content runs locally.

![Level 5 in progress (screenshot taken before the lives and tour changes)](screenshots/gameplay.png)

## Controls

| Input | Action |
| --- | --- |
| WASD or arrow keys | Steer the boat. Release the keys to decelerate. |
| Mouse | Aim the lighthouse while steering. |
| E within 48 px of a live survivor | Pick up the closest person. This works even before discovery (in the dark too). |
| E in the harbor | Unload everyone aboard. |
| Esc | Pause or resume oxygen, visibility memory, boat, dinghy and lighthouse. In the shop's first-visit tour: skip the tour. |
| Left-click | Use the launch, shop, continue and retry buttons, the shop tour's NEXT / GOT IT / SKIP, and the Oxygen Boost button during a level. With the **Rescue Dinghy** bought: click a lit survivor to send the dinghy. |

The controls of Levels 1–5 did not change. The only new gameplay input is the dinghy click, and it does nothing unless the dinghy has been bought.

## The ten levels

Each level has its own survivors, positions and individual oxygen budgets, defined in a `LevelDefinition` resource (`resources/levels/level_1.tres` to `level_10.tres`). Only that level's survivors are created, and a level succeeds only when enough of them are **delivered to the harbor** (aboard is not delivered).

| Level | Title | Survivors | Lives | What is new | New shop card for it |
| ---: | --- | ---: | ---: | --- | --- |
| 1 | First Light | 2 | 1 | Guided tour, mouse cue | — |
| 2 | Two Signals | 3 | 1 | Three survivors, budgets that bind | — (winning it opens the **shop**) |
| 3 | Crossing Currents | 4 | 2 | A spare life | Boat Capacity |
| 4 | Rocky Waters | 5 | 2 | The boat no longer waits for the mouse | Boat Engine |
| 5 | Last Light | 6 | 3 | Six survivors | Oxygen Boost |
| 6 | The Darkening Sea | 6 | 3 | **Night**: the beam reaches only 422 px of its 660, so the far corners lie beyond it. Survivors out there fire a **flare** every 10 s. Air no longer goes "smallest to the nearest". | Lighthouse Power |
| 7 | Distress Signal | 7 | 3 | Flares everywhere, every 4 s; seven survivors spread over the whole chart. Nearest-first costs a star in every tested layout: who goes first is the decision. | Rescue Dinghy |
| 8 | Race Against the Dark | 7 | 3 | The night **deepens while you play** (beam 601 → 304 px over 100 s). Find people early, while the light still reaches them. Flares every 9 s. | — (no new card) |
| 9 | The Breaking Point | 8 | 3 | A wreck: survivors drift in **groups of three** far from the harbor. Capacity, routing and air all matter at once. Flares every 8 s. | — (no new card) |
| 10 | One Last Light | 7 + 1 | 3 | The longest night (beam 462 → 264 px over 120 s), flares every 7 s, and **one last signal**: when the sea seems clear, a final flare goes up far out. Winning plays the **dawn finale**. | — (no new card) |

The boat starts with **one seat**, and every level can be finished — with three stars — without a single upgrade (see "Balance" below). Upgrades make it faster and safer, not possible.

**Boat arrival (Levels 1 to 3).** Oxygen and the beam start at GO!, but the boat stays away. In Level 1 a "MOVE YOUR MOUSE" hint appears above the lighthouse until the player first moves the mouse (at least 24 px), and for at least 5 seconds after it appears: a quicker move counts at once (the boat's wait starts) and is remembered, and the hint then fades by itself when its 5 seconds are up. In Levels 2 and 3 there is no hint. After that first mouse move the boat waits 5 seconds in Level 1 and 3 seconds in Levels 2 and 3, then sails in and steering switches on. From Level 4 the boat sails in during the countdown. `boat_waits_for_mouse` and `boat_delay_after_mouse` in each level file control this.

**Level 1 guided tour** (`show_tour`) and the Levels 1–2 progress-bar callout (`show_progress_callout`): a gold callout explains the progress bar while the boat is on its way; a spotlight panel shows WASD and the arrow keys until the player first steers, and for at least 5 seconds after it appears (the boat steers at once; an earlier steer is remembered and the panel then goes by itself); and E bubbles explain pickup and drop-off. The 5-second minimums of this panel and of "MOVE YOUR MOUSE" stop while the game is paused and start afresh on a retry (`MIN_MOVE_SECONDS` in `tour_overlay.gd`, `min_visible_seconds` in `mouse_cue.gd`).

**First-sighting warning** (`first_sighting_message`). The first time a survivor is spotted in an attempt, a gold banner warns for about six seconds: Level 1 "Careful! If one person drowns, the game is lost.", Level 3 "… two people …", Level 5 "… three people …" (the levels where the number of lives changes; Levels 6–10 keep three lives).

**How long messages stay.** Temporary messages stay long enough to read: the notice line in the bottom bar and the gold banner stay 5–7 seconds, longer text longer (`reading_seconds` in `main.gd`). A newer notice replaces the old one on the same line, so they never stack; a less urgent one waits 2.5 s after an urgent one, as before. The banner and the Level 1–2 progress-bar callout share the spot under the top bar: a banner that is up when the callout comes waits and shows again, in full, afterwards. A banner still running when a level ends is not left behind the results.

**Nothing covers anything else.**
- **Tour panels.** The Level 1 MOVE YOUR BOAT panel and the E prompts sit over the boat. If that would cover something, they sit under the boat instead: the gold banner, the progress callout, the title card, or a survivor's AIR readout. A prompt is also pushed further down past a readout. MOVE YOUR BOAT then stays under the boat until it goes, even after the banner has faded. In the rare case where neither side is clear, it takes the side that covers less.
- **Speech bubbles.** The "Bye!" bubble at the harbor rises from just above the HARBOR sign, and above BRING THEM HERE while the harbor calls. Near the top of the chart, while the banner or the callout is up, a bubble sits under the boat and points up at it. Bubbles stay inside the chart even while they pop in.
- **Oxygen Boost hint.** It normally sits beside its button. If it would cover a survivor's AIR readout, it moves lower beside the button or above it, wherever covers least. Survivors still hidden in the dark do not count, so the hint never gives them away.
- **Heart-break caption.** It sits lower and outlined, clear of the LIGHTHOUSE label.
- **Bottom line.** It is emptied when a new attempt starts or the level is left, so the last attempt's news never sits under the countdown.

None of this changes how long anything stays on screen.

### Night, flares and the last signal (Levels 6–10)

- **Night** (`darkness`, `darkness_end`, `darkness_ramp_seconds`). Darkness *d* shortens the authored part of the beam to (1 − 0.6 *d*) of its 660 px and darkens the water. Light upgrades add their full length on top (+110 px each), so they matter most in the dark: in Level 6 Lighthouse Power level 1 turns a 422 px beam into 532 px, enough to reach every corner; in Level 10 at full dark level 2 keeps 484 px instead of 264. Levels 1–5 have darkness 0 and the full beam.
- **Flares** (`flare_interval`, `flare_beyond_beam_only`). A survivor the beam has not lit fires a red flare every few seconds (staggered per survivor). A flare shows *where* someone is, never their air — the beam is still needed for that. In Level 6 only survivors beyond the beam's reach fire flares.
- **Last signal** (`last_signal` on a survivor). In Level 10 the eighth survivor is not in the water at the start and is not on the progress bar or the map card ("7 survivors"). When nobody else is left in the water (everyone aboard, delivered or lost), their flare goes up, a banner says "ONE LAST SIGNAL! Someone is still out there.", the bar grows from 7 to 8, and their air starts — fitted to the trip from wherever the boat is at that moment, including unloading first.
- **Dawn finale** (`finale`). After the last delivery of Level 10 the night lifts, the beam sweeps once around the sea, the water turns to dawn and "DAWN BREAKS — The longest night is over. The last light held." rises. About five seconds later the campaign summary opens.

### Level map

The game opens on the level map: ten cards in two rows of five, each with its number, title, best rating (0–3 stars), survivors and lives, and PLAY / REPLAY. A level opens once the level before it has been won (at least one star); until then its card is grey and LOCKED ("Win Level N first"). The furthest open level is marked NEXT; Level 10 is tagged FINALE. The header shows the total stars (of 30), the Light Points and a **SHOP** button (closed, "SHOP · OPENS AFTER LEVEL 2", until the shop opens). The map is reached from the results screen, the GAME LOST screen, the campaign summary and the pause menu (which leaves the running level without a result). Replaying pays only for stars not earned before, and the shop always sells for the furthest open level.

### Survivors and oxygen

**Random layouts.** Every attempt (first try, retry, replay) scatters the survivors at random (`scripts/survivor_layout.gd`). Spots: at least 40 px of open water to every rock and the island; 90 px inside the chart's left, right and bottom edges and below the banner strip at the top; at least the level's `min_spacing` between any two survivors (170 px in Levels 1–6, 160 in 7, 150 in 8, 145 in 10; 100 inside a wreck group in 9); 260 to 820 px from the harbor; 120 px from the lighthouse; not under the Level 1 mouse hint. Of 40 draws the most spread-out one is kept. In Level 9 group centres stay 230 px apart and at least 380 px from the harbor, and each group's survivors drift within 95 px of its centre. If no draw satisfies every rule, the game uses the level file's positions and prints a warning (the tests check this never happens across many seeds).

**Air is fitted to the layout** with a beginner model: the starting boat (one seat, 100 px/s), one survivor per trip, routes 40% longer than a straight line, 3.5 s of hesitation per trip plus the level's `search_seconds` (2–3 s in the dark levels), counting the Levels 1–3 wait. Each budget is raised in 5-second steps until that beginner still arrives with at least **40%** of the survivor's air left, before the red zone at 25%.

- Levels 1–5 (`air_order = NEAREST_FIRST`): the smallest budgets go to the survivors nearest the harbor, so "nearest first" always works. This is exactly the original algorithm; the expansion suite checks that seeded Levels 1–5 layouts and budgets are identical to the five-level game.
- Levels 6–10 (`MOST_URGENT_FIRST`): the budgets are dealt to random spots, so a far survivor can have the least air. Air is fitted for "the one with the least air first", and raising keeps that order, so the AIR labels always show a working plan. "Nearest first" is no longer safe: in the balance suite it would cost a star (or a life) in 2 of 5 seeded Level 6 layouts, 5 of 5 in Levels 7–9 and 4 of 5 in Level 10.

The level files' survivors are the minimum air budgets and the fallback positions:

| Level | Survivor: position → oxygen |
| ---: | --- |
| 1 | #1 (215, 335) → 120 s · #2 (640, 200) → 150 s |
| 2 | #1 (845, 205) → 35 s · #2 (380, 495) → 60 s · #3 (520, 520) → 115 s |
| 3 | #1 (860, 425) → 35 s · #2 (680, 170) → 60 s · #3 (305, 175) → 125 s · #4 (330, 485) → 95 s |
| 4 | #1 (900, 200) → 30 s · #2 (720, 500) → 40 s · #3 (480, 240) → 65 s · #4 (150, 300) → 120 s · #5 (420, 500) → 90 s |
| 5 | #1 (850, 500) → 35 s · #2 (660, 190) → 55 s · #3 (330, 200) → 80 s · #4 (130, 400) → 170 s · #5 (420, 500) → 100 s · #6 (180, 170) → 140 s |
| 6 | 35 · 50 · 65 · 85 · 110 · 140 s |
| 7 | 30 · 40 · 55 · 70 · 90 · 115 · 140 s |
| 8 | 30 · 40 · 50 · 65 · 85 · 110 · 135 s |
| 9 | 35 · 45 · 55 · 70 · 85 · 100 · 120 · 145 s |
| 10 | 30 · 40 · 55 · 70 · 90 · 115 · 140 s, last signal 45 s (raised for the trip when it goes up) |

Levels 6–10 are generated from the table in `tools/make_levels.py` (positions are listed there); the `.tres` files remain ordinary resources that can be edited in Godot. There is no time limit in any level: oxygen is the only pressure. (`time_limit_enabled` would bring back a deadline; the tests use it as a quick way to fail a level.)

### Stars, Light Points and the shop

Every won level is rated: **1 star** for finishing, **+1** if nobody drowned, **+1** if everyone you saved was picked up before their air turned red. Each survivor's label shows the air left ("AIR 1:52"); it turns yellow at half and red, with a pulsing ring, at a quarter of that survivor's own air. Stars are paid out as **Light Points**: 1 star = 50, 2 = 100, 3 = 200 in Levels 1–5, and 1.5 times that (75 / 150 / 300) in Levels 6–10 (`reward_scale`). Only new stars pay: replaying for the same rating gives nothing, improving pays the difference. A lost level pays nothing. A perfect campaign earns **2500** points (5 × 200 + 5 × 300, checked against the code and by a full-campaign test); every tier in the shop costs **2950** together, so not everything can be bought — the shop is a set of choices, and there is no farming.

**The shop opens with Level 3.** Levels 1 and 2 teach the basics: after Level 1 the results screen shows "SHOP · OPENS AFTER LEVEL 2" (disabled). The first win of Level 2 shows a compact gold **SHOP UNLOCKED!** panel on its results screen — "Upgrade your boat with Light Points!" and "Boat Capacity available — 300 LP", nothing more — that fades in a moment after the results while its border warms up, and the SHOP button is highlighted and focused (SHOP, LEVELS and CONTINUE TO LEVEL 3 as before). Two three-star levels (400 points) afford Boat Capacity level 1 at once; 300 points (3 + 2 stars) also do. From then on, every first win that opens a new upgrade (Levels 2–6, for Levels 3–7) shows a **NEW IN THE SHOP** panel, and that card carries a NEW tag until its first purchase. Levels 7–9 open no new card, so their wins announce nothing. The shop opens from the results screen after a win and from the level map; never during a level or its countdown, on the GAME LOST screen or on the campaign summary. Each screen of the shop says that upgrades are optional.

**The first shop visit is a short guided tour** (once per campaign, from the results screen or the map). Each step waits for the player:

1. The screen dims slightly and a pulsing gold spotlight sits on the Light Points balance: "These are your Light Points!" — **NEXT**.
2. The spotlight glides to Boat Capacity (soft golden glow, the other cards dimmed): "Upgrade Boat Capacity to rescue two people at once!", with a note: "Upgrades have levels. Each level costs more than the last, up to MAX LEVEL." — **GOT IT**. With too few points the note adds "The first level costs 300 LP. Win more stars to earn the rest.".
3. The tooltip goes, a gentle highlight stays on Boat Capacity, and the shop works as always. Clicking its UPGRADE button flashes the card, throws a few sparks and stamps **BOAT CAPACITY LEVEL 1!** over the card's name and tier; buying ends the tour. Nothing is forced: BACK leaves without buying, and the level can be played without the upgrade.

While a tooltip is up the overlay swallows every click and the shop buttons cannot take keyboard focus, so nothing behind it can be bought or left by accident (the purchase code refuses too). Enter presses NEXT / GOT IT; **SKIP** or Esc ends the tour at once. It starts only once: leaving, skipping or buying never brings it back, nor does a replay. RESTART CAMPAIGN shows it again (`RescueEconomy.shop_tour_seen`). Every later purchase gets the same short celebration ("BOAT ENGINE LEVEL 1!", "BOAT CAPACITY / MAX LEVEL!", "OXYGEN BOOST READY!", "RESCUE DINGHY UNLOCKED!"). The stamp stays for five seconds over the bought card's name and tier, which it repeats, so the card's new effect lines, the next price and the button stay readable; it lets every click through. Buying the next tier of the same card replaces its stamp instead of stacking a second one, and a stamp too long for one line breaks after the name.

The shop shows **five cards**: Boat Capacity, Boat Engine and Lighthouse Power on top, the Oxygen Boost and the Rescue Dinghy centred below. Each card shows an icon, the name, its tier ("LEVEL 1/2", "SINGLE USE" or "PERMANENT") with one bar per tier, a one-line description, what it does now ("Current: 2 survivors"), what the next step adds ("Next: Carry 3 survivors"), a status line and the button. A card is grey while it is locked ("Unlocks at Level N", buyable from the first win of Level N − 1) or its next step costs more than the balance ("Need 150 more points"), and in colour with a gold border when it can be bought. The button says what a click does: "UPGRADE · 450 POINTS" for a tier, "BUY · 400 POINTS" for the boost and the dinghy. When there is nothing left to buy the card turns teal and says **MAX LEVEL** (a tiered upgrade at 2/2), **READY TO USE** (a boost bought and not used yet), **OWNED** (the dinghy) or, greyed, **USED** (the boost after it was used: once per campaign, it is never sold again). After a purchase the balance, the card's tier, effect lines, next price and every other card's state update at once.

| Upgrade | Tier | Effect | Price | First available |
| --- | --- | --- | ---: | --- |
| Boat Capacity | 1 / 2 | 2 seats / 3 seats | 300 / 450 | Level 3 (after winning Level 2) |
| Boat Engine | 1 / 2 | speed +18% / +36% in total | 300 / 400 | Level 4 (after winning Level 3) |
| Oxygen Boost | single use | once per campaign: +15 s for everyone in the water | 400 | Level 5 (after winning Level 4) |
| Lighthouse Power | 1 / 2 | beam +110 px long and +0.10 rad wide / another +110 px and +0.10 rad | 200 / 300 | Level 6 (after winning Level 5) |
| Rescue Dinghy | permanent | a slow one-seat dinghy fetches a lit survivor near the harbor | 600 | Level 7 (after winning Level 6) |

**Tiers.** The unlock level is first availability only. Once a card is open, its next tier needs nothing but the previous tier (which owning the card's current level means) and the points: there are no later level gates and no cooldowns, so both tiers can be bought in the same visit, right after the card opens. No upgrade has more than two tiers, and every purchase past the last one is refused without touching the balance. A second click on the card just bought within 0.35 s is treated as the rest of a double click and ignored, so one double click never buys two tiers; a deliberate second click after that buys the next tier as usual. The effects are set from the tier level each time (capacity = 1 + level, speed = 1 + 0.18 × level, beam = night beam + 110 px × level), never added to the previous value, so level starts, retries and repeated purchases cannot stack them. The engine's two tiers add up (+18% each, +36% in total), exactly as the old Faster and Turbo Engines did; they do not compound (that would be +39%).

The old shop sold eight items. Each is now one tier of a card: Extra Seat = Boat Capacity 1, Third Seat = Boat Capacity 2 (500 → **450**, as specified for the redesign), Faster / Turbo Engine = Boat Engine 1 / 2, Brighter Lighthouse / Lighthouse Lens = Lighthouse Power 1 / 2; the boost and the dinghy are unchanged. The old Level 8–10 gates on Turbo, Third Seat and Lens are gone. The game keeps no save files, so nothing old is loaded at start, but `RescueEconomy.restore()` turns a list of old item ids into tiers if old state ever has to be carried over. Prices, tiers, unlock levels and every word on the cards live in one place, `scripts/shop_catalog.gd` (`SHOP_UNLOCK_LEVEL` is 3); `scripts/rescue_economy.gd` keeps one number per upgrade (`levels`) and is the only place that sells; the stars-to-points table is `points_for_stars` there.

**Economy.** Prices, rewards, stars, the replay rule and every level are unchanged apart from the 450-point third seat. The campaign pays 2500 at most (three stars everywhere), 1250 with two stars everywhere and 625 with one. With three stars everywhere and that upgrade bought first, the earliest each tier can be in play is: Boat Capacity 3 / 5, Boat Engine 4 / 5, Oxygen Boost 5, Lighthouse Power 6 / 6, Rescue Dinghy 7 (before: Third Seat 9, Turbo 8, Lens 10). A perfect capacity-first campaign buys both seats for Levels 3 and 5, the engine for 7 and 8 and the lighthouse for 9 and 10, with 550 left; every strategy leaves at least 450 points' worth unbought. Two stars everywhere buys about three tiers (for example seat 2 for Level 4, seat 3 for Level 8 and engine 1 for Level 10), one star everywhere one or two (seat 2 for Level 7). No price was changed to rebalance this; see TESTING.md for the analysis and the balance runs with the new upgrade states.

**Rescue Dinghy.** Bought, it waits in the harbor during every level, with a dashed orange ring showing its reach (480 px from the harbor). Click a survivor the beam (or the boat) has lit inside that ring and it sails out on its own along a rock-free route, takes that one person aboard and brings them home, where they count as delivered. Its limits keep the boat the hero: one seat and one trip at a time, 70 px/s (the boat starts at 100), only lit survivors inside its reach, and the survivor's oxygen keeps running until it arrives. If the boat gets there first, the dinghy turns back empty. A dinghy pickup in the red costs the third star like any other. Hovering a lit survivor explains what a click would do ("Click to send the dinghy", "beyond the dinghy's reach", "the dinghy is out").

**New upgrade moments.** The first time the boat is ready after a purchase, the game pauses for five seconds for each new upgrade: "GREAT! YOU ADDED A SEAT" (the new seat dot glows), "ENGINE UPGRADED!" or "ENGINE AT MAX LEVEL!" (the camera glides in on the boat's exhaust), "LIGHTHOUSE POWERED UP!" or "LIGHTHOUSE AT MAX POWER!" (the camera on the lighthouse), "RESCUE DINGHY READY!" (the camera on the dinghy). Each tier gets its own moment: both seats bought in one visit show "carries 2 survivors" and then "carries 3". Each moment is shown once. In Levels 6–10 the level's title card waits, hidden, while a moment is up and holds and fades once play starts, so the two never overlap.

**Oxygen Boost.** If the player owns an unused boost, the game asks before the next level "Take the Oxygen Boost into this level?". With YES a "+15 s" button sits at the lower left of the sea; it shakes whenever a survivor's air turns red, and a click adds 15 seconds to everyone still in the water (not to a last signal that has not gone up yet). While nobody is alive in the water (everyone left is aboard or home, or in Level 10 only the last signal is still to come), the button is greyed out and a click does nothing, so the boost cannot be wasted. It lights up again as soon as someone is in the water. Only a click that gives the air uses it up. Until then it stays the player's: across levels, lost levels, retries and trips to the shop or the map it is offered again at every level start (a retry keeps the YES or NO of that level), and it is never given away or replaced for free. Like everything else it lasts for the session and is reset by RESTART CAMPAIGN.

### Ending a level

- **Victory** when every survivor is delivered or lost and the deliveries reach the level's requirement (everyone in Levels 1 and 2). In Level 10 that includes the last signal.
- **Losing a life.** Each drowned survivor costs one heart: a big heart rises into the dimmed screen and breaks ("Survivor 02 drowned · 1 life left"). If a life is left the game is frozen for that moment and then continues.
- **GAME LOST · Level N** when the last life goes: one drowned survivor in Levels 1 and 2, two in Levels 3 and 4, three from Level 5 on.

**RETRY LEVEL N** restores positions (a new random layout), oxygen, visibility, the boat, the dinghy, the night and the lives, keeps the points and every upgrade, and plays the countdown again.

After a won level the results screen shows the stars, the Light Points earned with the new balance right under them, any unlock panel, and — before Levels 6 to 10 — a teaser for the next level ("NEXT · LEVEL 6 · THE DARKENING SEA"), with SHOP, LEVELS and CONTINUE TO LEVEL N+1. After Level 10 (and its finale) the campaign summary shows **ALL TEN LEVELS COMPLETE**, a row of ten badges with each level's best stars, the survivors rescued, the stars (of 30), the Light Points earned, how many levels were perfect ("A flawless campaign!" at 10 of 10), the upgrades bought, LEVELS and RESTART CAMPAIGN.

## The top bar

Icons instead of captions, left to right: the **lifeboat with one dot per seat**, the **hearts** (one per life: 1 in Levels 1 and 2, 2 in Levels 3 and 4, 3 from Level 5), the **progress bar** (green from the left for delivered, pale green for aboard the boat or the dinghy, red from the right for drowned, grey for still in the water, a gold tick where enough survivors are delivered to win, and "n/N"), and the **Light Points** balance. Top right: "LEVEL n". There is no clock.

On the boat itself, every seat is drawn on deck and a green badge above the boat shows one person per survivor aboard. When every seat is taken the harbor blinks gold and shows "BRING THEM HERE" until the boat is back; pressing E at a survivor with a full boat pops "Boat full! Unload at the harbor first.". Pickups pop "Got you!", unloading "Bye! You're safe.", and the dinghy's return "Safe! The dinghy is back.".

## Balance

`tests/balance_suite.gd` plays every level with a bot that steers the real boat with the movement keys along rock-free routes, aims the beam and presses E: five seeded random layouts per level with no upgrades, and the reachable upgrade states (including a dinghy-assisted run in Levels 7, 9 and 10). Every run must deliver everyone with three stars and at least 8 s of air left at every pickup. Without upgrades the tightest air left at a pickup is about 14–28 s in Levels 6–10 (15–28 s in Levels 1–5); Level 9 takes about 140–160 s with one seat and 90–105 s with three. A bot knows the map in advance, so this proves a good route exists and how tight it is — not how long a person needs to find everyone in the dark. See [TESTING.md](TESTING.md) for the numbers and the playtests still needed.

## Design history

| System | v0.1 | v0.2 (five levels) | This branch (ten levels) |
| --- | --- | --- | --- |
| Search | Automatic rotating beam | Mouse aim, visual memory, local detection | + night that shortens the beam, distress flares |
| Levels | One map | Five authored, data-driven levels | Ten; Levels 6–10 add night, flares, wreck groups, most-urgent-first air and a last-signal finale |
| Boats | Three-seat boat | One boat, upgraded between levels | + the Rescue Dinghy |
| Economy | Shop after each round | 1–3 stars, Light Points, always-visible shop | Shop opens with Level 3; five cards, three with two tiers, one new card per level from 3 to 7; harder levels pay 1.5× |

The earlier two-boat design (an autonomous emergency boat dispatched by right-click) remains removed; the Rescue Dinghy is a separate, optional, left-click shop item with its own limits.

## Project structure and tuning

The editable level is `scenes/main.tscn`. It instances the boat, lighthouse, harbor and rock scenes and has an empty `World/Survivors` node into which the manager spawns each level's survivors. `scripts/main.gd` builds the HUD and screens and forwards input. `game_manager.gd` loads levels, applies the win and fail rules, the night and the last signal, the dinghy's rules and the campaign flow; `rescue_economy.gd` holds ratings, points and owned items; `shop_catalog.gd` lists the shop. `level_definition.gd` and `survivor_spec.gd` are the Resource types behind the level files. `survivor_layout.gd` places survivors and fits their air. `rescue_dinghy.gd` moves and draws the dinghy, finding its way with `route_planner.gd` (a visibility graph tested with the boat's own hull, also used by the balance bot). `distress_flares.gd` draws the flares and `campaign_ribbon.gd` the summary's ten badges. `shop_spotlight.gd` draws the shop tour's dim, spotlight and tooltip placement and the purchase celebration; the tour's steps live in `main.gd` (`_start_shop_tour`). The HUD widgets are `seat_display.gd`, `rescue_progress.gd`, `points_badge.gd`, `floating_text.gd`, `star_row.gd`, `shop_icon.gd`, `boost_button.gd`, `hud_icons.gd`, `mouse_cue.gd`, `tour_overlay.gd`, `life_heart.gd` and `heart_break.gd`. The survivor states are `ACTIVE`, `ON_BOAT`, `DELIVERED`, `LOST` and `DORMANT` (a last signal not yet in the water).

| Designer control | Default | Edit location |
| --- | --- | --- |
| Survivors: id, position, oxygen, last signal | See the tables above | `survivors` in each `resources/levels/level_N.tres` (Levels 6–10 also in `tools/make_levels.py`) |
| Time limit, losses allowed (lives − 1), mouse cue | off; 0 in Levels 1–2, 1 in 3–4, 2 from 5; Level 1 only | The same level file |
| Boat waits for the mouse, its delay, guided tour, first-sighting warning | Levels 1–3, 5 s, Level 1 only, Levels 1, 3 and 5 | The same level file |
| Title card, next-level teaser, finale | Levels 6–10, Levels 6–10, Level 10 | `intro_text`, `teaser`, `finale` in the level file |
| Darkness, its ramp, flares | 0 / none in Levels 1–5; see "The ten levels" | `darkness`, `darkness_end`, `darkness_ramp_seconds`, `flare_interval`, `flare_beyond_beam_only` |
| Layout spacing, wreck groups, air order, search allowance | 170 px, none, nearest first, 0 s in Levels 1–5 | `min_spacing`, `cluster_size`, `air_order`, `search_seconds` |
| Reward multiplier | 1.0 in Levels 1–5, 1.5 in 6–10 | `reward_scale` |
| Shop items: price, unlock level, first phase; shop opening | See the shop table; Level 3 | `scripts/shop_catalog.gd` |
| Points per rating, starting capacity | 0 / 50 / 100 / 200, 1 | `scripts/rescue_economy.gd` |
| Boat handling | 100 px/s, acceleration 300 and deceleration 240 px/s² | `scripts/player_boat.gd` |
| Pickup and proximity radius | 48 px, 64 px | `scripts/player_boat.gd` |
| Speed improvement | 18% of base per rank | `speed_bonus_per_level` in `scripts/player_boat.gd` |
| Lighthouse turning rate, range, cone width, night shortening | 6 rad/s, 660 px, 0.48 rad, 60% at full dark | `scripts/lighthouse.gd` |
| Dinghy speed, reach | 70 px/s, 480 px | `scripts/rescue_dinghy.gd` |
| Layout and air-fitting rules | See "Survivors and oxygen" | constants at the top of `scripts/survivor_layout.gd` |
| Visibility memory | 3 s | `scripts/survivor.gd` |
| Harbor delivery radius | 62 px | `scripts/harbor.gd` |

After changing a level's survivors, oxygen or layout rules, run `godot --headless --path . --fixed-fps 60 --script res://tests/balance_suite.gd` (add `-- 7` to play only Level 7). `tests/tools/plan_report.gd` prints clearances, route lengths and suggested oxygen budgets while authoring.

Rocks and the island block the hull. Rocks do not occlude the beam. There is no disk save: points, ratings and upgrades live for the current application session, as before.

## Windows and editable source

Play directly in Godot on Windows. To build a standalone executable, install the matching 4.7.2 Standard export templates and use the included **Windows Desktop** x86_64 preset. To create an editable source ZIP, run `python tools/package_project.py` from the checkout. See [TESTING.md](TESTING.md) for the verification environment, commands, results and known limitations.
