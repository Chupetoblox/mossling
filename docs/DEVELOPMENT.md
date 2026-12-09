# Development guide

## First time setup

1. Install [Rokit](https://github.com/rojo-rbx/rokit/releases) and run `rokit self-install`.
2. From the repo root:

   ```sh
   rokit install
   wally install
   rojo sourcemap default.project.json -o sourcemap.json
   wally-package-types --sourcemap sourcemap.json ServerPackages/
   rojo plugin install
   ```

   `wally-package-types` re-exports the package types so the strict type check passes. Run it again
   after every `wally install`.

## Sync to Studio

1. `rojo build default.project.json -o mossling.rbxl` and open the file in Studio (first time only).
2. `rojo serve`
3. In Studio: Plugins → Rojo → Connect.

Source files are the truth: edit them on disk, never the scripts inside Studio.

## Checks

The same commands CI runs:

```sh
stylua --check src tests scripts
selene src tests scripts
lune run scripts/analyze
lune run tests/run
rojo build default.project.json -o mossling.rbxl
```

## Architecture

- `src/server/Main.server.luau` and `src/client/Main.client.luau` are the only scripts with logic. They boot
  modules in an explicit order: every `init`, then every `start`.
  `src/character/Animate.client.luau` is empty on purpose: it replaces Roblox's avatar animation script.
- `src/shared/net/Remotes.luau` is the single declaration of remotes. `ServerNet.listen` applies the
  rate limit and the parser before a handler runs.
- `src/shared/logic` is pure Luau with relative string requires, so Lune can test it headless.
- `src/shared/config` holds all tuning data.
- Runs: `RunSessionService` owns the lifecycle (hub → preparing → active), `RunSession` advances
  `ArenaSim` (pure, tested) and publishes the changes. Clients only render.
- Scenery is built by each client (`src/client/world`), so server cost does not grow with parts per
  player. Terrain written by a client is local.
- `DataService` owns persistence (ProfileStore). The schema is versioned in `ProfileSchema`: add a
  migration step and bump `currentVersion`; never edit a released step.

## Data in Studio

Studio uses the `PlayerDataStudio` store. A local place file has no DataStore access, so ProfileStore
warns and keeps data in memory only. To test persistence across sessions, publish the place and enable
Game Settings → Security → Enable Studio Access to API Services.
