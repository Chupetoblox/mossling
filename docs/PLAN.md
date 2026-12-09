# Phase 0 + vertical slice — plan

Full task and acceptance criteria: `C:\Dev\Vault\Vault\Task\mossling-fase0-vertical-slice.md`.

## Phases

Each phase ends with a Studio playtest (clean Output, screenshots) and small commits.

| # | Phase | Delivers | Status |
|---|---|---|---|
| 0 | Foundation | Rokit toolchain, Rojo project, boot order, typed and rate-limited remotes, ProfileStore with versioned schema, config modules, Lune tests, GitHub Actions CI | done |
| 1 | Base run | Hub, Start Run portal, per-player arena, third-person controls (PC + touch), growing camera, auto attack, eating = +1 Size | done |
| 2 | Mutations | XP curve, soft pause, 1-of-3 cards, at least 6 mutations with 3 levels | done |
| 3 | Metamorphosis | Metamorphosis cinematic (cocoon, pause, reveal, VFX, sound) through a ladder of distinct bugs | done |
| 4 | Hordes and boss | Server data enemies, unreliable snapshots, pooled interpolated rendering, 3 behaviours, boss, phase scaling, performance budget | done |
| 5 | Meta and terrarium | Run summary, DNA, 4-node permanent tree, terrarium slots, income and capped offline earnings, visible terraria | done |
| 6 | Art, UI and feel | Golden-hour lighting preset, macro meadow, original bug models, mobile-first UI, audio | built; the mix still needs to be listened to |
| R | Eat-to-evolve redesign | Edible tiers per form, combo, dash on Space, dodge-and-ram boss, shorter runs (see below) | done |
| 7 | Close | End-to-end verification, evidence for the user; push and PR only after approval | done |

## Decisions

- Test runner: Lune instead of TestEZ, so pure-logic specs run headless in CI.
- Pure logic lives in `src/shared` without Roblox API dependencies so Lune can require it.
- Feature branches start from `develop`; phase 5 is on `feature/meta-and-terrarium` and phase 6 on `feature/audio-and-feel`, stacked on it.
- Strict mode is enforced with `luau-lsp analyze` (local and CI), not only declared.
- `src/shared` modules use relative string requires, which resolve both in Roblox and in Lune.
- Studio has its own data store (`PlayerDataStudio`) so playtests never touch live data.
- The meadow and the golden-hour preset were pulled ahead of phase 1: they set the scale the camera, bug and arena are built on. Scenery is generated from source with a fixed seed.

- Each client generates its own scenery (hub or its arena); the server only keeps invisible collision for the hub. Arenas are 800 studs apart and `StreamingEnabled` is off.
- Enemies are server data from phase 1 (reliable spawn/remove events, unreliable position snapshots, pooled rendering), so phase 4 only adds behaviours, boss and scaling.
- The server follows its own copy of the player position at no more than walk speed, so teleporting does not collect food.
- The arena freezes while a mutation card is open; the server only accepts a choice that is part of its own offer.
- Dash is client movement; the server grants it a matching distance allowance that recharges with the dash cooldown.
- The chrysalis is the transition itself, not a playable form. The server freezes the arena for the cinematic and applies the new bonuses, with full health, when it ends.
- Forms are a ladder of distinct bugs rather than one species growing up, to make reaching a big one a goal: larva → ladybug (Size 60) → rhino beetle (220) → mantis (500). Each is bigger and stronger than the last (`config/Forms.luau`). The Wolf Spider was toughened to match (1700 health, 20 contact damage).
- Audio comes from the APM Music and Pro Sound Effects libraries available in Roblox; see `ART.md`.
- The default player list is hidden: it would cover the Leave button.
- A card on the left shows the next form as a black silhouette with the Size to reach; it takes its colours when unlocked.
- Damage, shield and run outcome are decided by the server. One short breather between hits keeps a crowd from erasing the player.
- Victory or defeat freezes the arena and shows a summary with the DNA earned. Leaving a run early pays nothing.
- The final bug of a run moves into a terrarium of 4 slots, which keeps the 4 that earn the most.
- Terrarium income is paid by the server every second; offline income is added once when the profile loads (half rate, up to 8 hours).
- Each player's terrarium is replicated as player attributes and drawn by every client on rings around the hub.
- Enemies are drawn without their own shadows and slightly smaller than their model; the far ones update every third frame.

## Eat-to-evolve redesign

Playing the slice felt slow and the boss died just by standing near it, so the run changed. Where this
disagrees with the decisions above (auto attacks, XP levels, timed hordes), this section wins.

- Each form eats a longer menu (`config/Species.luau`): larva pollen; ladybug adds grass, petals and aphids;
  rhino beetle adds flowers, mushrooms and ants; mantis adds pebbles, wasps and spiderlings. Eating is
  instant on contact. What is still too big hurts if it can; what is edible runs away.
- Eating without stopping builds a combo that multiplies Size and speeds the bug up.
- There is no XP: one 1-of-3 mutation card per transformation. Mutations are about eating and moving.
- Dash is a base ability (Space, gamepad A or the on-screen button) through the Input Action System. Jumping
  was removed, and with it every scenery collision, which would otherwise trap the bug.
- The Wolf Spider marks where it will land, leaps and gets dizzy; only a dash on the dizzy spider hurts it.
  Five hits, losing a leg each time, faster and with more leaps as it goes (`config/Boss.luau`).
- The boss arrives 15 s after becoming a mantis, or at 5 minutes. The metamorphosis lasts 2.2 s.

## Setup status

- [x] Mandatory reading.
- [x] Branch created from `develop`.
- [x] `CLAUDE.md`.
- [x] `Roblox_Studio` MCP registered at user scope; server answers a `tools/list` probe.
- [x] Session restart so the MCP tools load; Workspace listed through the MCP.

## Reference notes

Used: Viral Game Anatomy, Pricing Curves and Upgrade Costs, Session Locking and Profile Libraries,
Data Schema Design and Migrations, Project Structure and Bootstrapping, Server Authority and
Validation, RemoteEvents/Unreliable Remotes, Interest Management, Snapshot Interpolation,
Lighting Untextured Art in Roblox.

`vip-locked` (skipped, use Creator Docs): Game Feel and Juice, Player Data Saving, Lighting Presets,
Phone and Tablet UI, Never Trust the Client, Validating Remotes, Rate Limiting.

## Verification log

- Phase 0: format, lint, type check, 28 specs and build pass. Studio playtest: both sides boot,
  profile snapshot round-trips, invalid purchase payloads are ignored, a burst of 30 requests is cut
  to 3 by the rate limiter.

- Phase 1: 36 specs. Studio playtest: button and portal start a run, eating and auto bite grow the bug
  (Size 23 with 10 aphids defeated in 45 s), camera zooms out, jump, leave and death return to the hub.
  Layout checked on a simulated Galaxy A06 (not on real hardware).
- Performance in Studio on the development PC: about 55 FPS in the hub and 45 FPS in a run with 85
  entities. Hiding the entities, scenery shadows or depth of field did not change it meaningfully.

- Phase 2: 47 specs. Studio playtest: first bite under 1 s and first mutation at about 5 s with a bot
  steering to the nearest food (a person will be slower); cards picked by key and by click; venom, pollen,
  pulse, magnet, glide and dash observed; leaving restores movement. Cards checked on a simulated
  Galaxy A06. About 49 FPS on the development PC. The default `Animate` script was still being injected
  since phase 0; it is now overridden from `StarterCharacterScripts`.

- Phase 3: 50 specs. Studio playtest on desktop and a simulated Galaxy A06: cocoon and reveal, cards held
  until the cinematic ends, camera, scenery and controls restored afterwards and when leaving halfway.
  A bot reaches the metamorphosis in about 1 minute. The two sounds load, but nobody has listened to them yet.

- Phase 4: 60 specs. Headless bot runs of the full timeline: 6 minutes, peak 121 enemies, about 0.2 ms of
  simulation per server step; a bot that keeps its distance wins 3 of 4, one that does not dies to the boss.
  Studio playtests with shortened timelines: horde, boss arrival, telegraphs, shell bubble, defeat and
  victory summaries (desktop and simulated Galaxy A06). One real-timeline run by a bot in Studio: ladybug
  at 2:22, up to 110 enemies, never under 36 FPS, defeated by the horde at 4:30, back to the hub on its
  own. Nobody has played a full run by hand yet.
- Horde performance in Studio on the development PC, worst case with 120 enemies around the player:
  about 40 FPS (46 in a normal run, 55 in the hub).

- Transformation ladder: 61 specs. Studio playtest with lowered thresholds: the three cinematics, the goal
  card (unlocked bug, then the next silhouette), shell bubble and camera on the tall mantis (desktop and
  simulated Galaxy A06). Headless bot runs at the real thresholds: a careful bot wins 4 of 4, a reckless
  one dies to the boss; the bot reaches each bug faster than a person would.

- Phase 5: 67 specs. Studio playtest on the local place (data kept in memory): a run pays DNA, the bug moves
  into the terrarium, upgrades can be bought and change the income, a full terrarium renders with the four
  forms. Summary, upgrade tree and welcome card checked on a simulated Galaxy A06 (welcome amount forced).
- Phase 5 in the published place: DNA, an upgrade and three residents survived rejoining, and three minutes
  away paid the expected offline DNA with its welcome card.

- Phase 6: 67 specs. Studio playtest: every cue loads and fires (music per place, eating, defeats, level up,
  damage, boss, defeat, upgrade) and music lowers on the summary. Nobody has listened to the mix yet.

- Redesign: 63 specs. Studio playtest with a steering bot at real values: ladybug at 0:15, mantis at 2:37,
  victory at 3:12, never under 40 FPS with 274 entity models. A shortened build checked cards, boss prompt and
  summary, and a simulated Galaxy A06 checked the boss screen. The simulated device did not register taps from
  the tooling, so the touch button was verified with a mouse click. Nobody has played the boss by hand and
  reported on it yet.

- Release v0.1.0 check, in the cloud place from Studio: all meshes load after the asset grants; on a simulated
  Galaxy A06 a steering bot went larva → ladybug (0:20) → rhino beetle (1:30) → mantis (2:39), beat the
  Wolf Spider at 3:10, and DNA and terrarium survived a rejoin. Only the known `203785492` warning in Output.

## Open items

- A playtest on a live Roblox server, on a real phone, and a real purchase are still unverified.

- Listen to the music and effects and adjust choices and volumes.
- `rbxassetid://203785492` warns "asset type does not match" on boot; nothing in the game tree refers to it.

- Terraria of several players at once have not been seen (needs a multiplayer test).

- Real phone test: the frame budget on low-end devices is still unknown.

- Rojo plugin is installed and `rojo serve` answers; connecting it is a manual click in Studio.
