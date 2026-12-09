# Mossling

Cozy-but-chaotic Roblox roguelite: hatch as a tiny bug, eat to grow +1, pick mutations and
metamorphose through runs of about 3 minutes that end against a giant boss. Every final form lives
on in an idle terrarium that earns DNA for permanent evolutions.

## Read first

1. This file.
2. GDD (design source of truth): `C:\Dev\Vault\Vault\Wiki\mossling-gdd.md`
3. Org code and product rules (they apply here): `C:\Users\tomyb\source\repos\Chupetoblox\CLAUDE.md`
4. Current plan and status: `docs/PLAN.md`

Read-only Roblox reference: `C:\Users\tomyb\source\repos\Chupetoblox\_reference\adam-does-roblox-vault`
(read only the notes you need, TL;DR first, skip `vip-locked`; Creator Docs win on conflicts).
Vault writing rules: `C:\Dev\Vault\Vault\Claude.md`.

## Stack

Luau `--!strict` · Rojo (sync/build) · Wally (packages) · StyLua (format) · Selene (lint) ·
Lune (headless unit tests) · ProfileStore (data, session locking). Tool versions are pinned with Rokit.

## Commands

Setup, sync and architecture details: `docs/DEVELOPMENT.md`.

| Task | Command |
|---|---|
| Install tools | `rokit install` |
| Install packages | `wally install`, then `rojo sourcemap default.project.json -o sourcemap.json` and `wally-package-types --sourcemap sourcemap.json ServerPackages/` |
| Live sync to Studio | `rojo serve` (then Connect in the Studio Rojo plugin) |
| Build place file | `rojo build default.project.json -o mossling.rbxl` |
| Format / check | `stylua src tests scripts` / `stylua --check src tests scripts` |
| Lint | `selene src tests scripts` |
| Type check | `lune run scripts/analyze` |
| Unit tests | `lune run tests/run` |

## Layout

```
src/server   entry point + services (authoritative game logic)
src/client   entry point + controllers (input, rendering, UI)
src/shared   config (design data), pure logic, networking definitions, types
tests        headless specs for the pure logic
docs         plan and technical notes
```

## Conventions

- Identifiers in English: camelCase functions/variables, PascalCase modules and types. Comments in Spanish.
- One server entry point and one client entry point; two-phase boot (`init`, then `start`) in explicit order. No loose scripts.
- Server-authoritative: the client only requests and displays. Every remote is declared in one place, typed, validated and rate limited.
- Balance lives in data modules under `src/shared/config`; logic never hardcodes tuning numbers.
- Short functions with one responsibility. No TODOs, placeholders or pseudocode.
- Monetization is cosmetic and convenience only (`docs/MONETIZATION.md`). Paid random items are forbidden.
- Original characters, names, UI and art only.

## Git flow

- Branch from `develop` (`feature/...`); never commit to `develop` or `main` directly.
- Small commits. Commit messages, PRs and issues in English.
- Never add co-author or AI attribution lines to commits or PR descriptions.
- **Do not push or open a PR until the user has seen screenshots/recording and approved.**
- PRs target `develop`. After the PR, add one entry to `C:\Dev\Vault\Vault\Wiki\mossling-bitacora.md` (append only).

## Studio testing

The `Roblox_Studio` MCP server is registered at user scope. Studio must be open with the project place.
Test every phase in Studio (play, read Output, screenshots) before starting the next one.
