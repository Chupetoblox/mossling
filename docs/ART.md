# Art, light and sound

Direction (GDD): a garden at bug scale during golden hour, with the feel of macro photography.

## Golden hour preset (`src/shared/config/GoldenHour.luau`)

Applied by the server to `Lighting`.

| Piece | Role |
|---|---|
| `ClockTime` 17.3, warm `ColorShift_Top` | Low amber sun with long soft shadows |
| Pink-grey `Ambient` and `OutdoorAmbient` | Shadows stay warm instead of blue or black |
| Atmosphere (density 0.36, peach colour, rose decay) | Hazy depth that hides the edge of the meadow |
| ColorCorrection (+contrast, +saturation, cream tint) | One coherent warm palette |
| Bloom and sun rays | Glow on pollen, dew and the portal |
| DepthOfField (far only) | Macro-lens blur behind the play area |

## Shapes and colour

- Everything is built from rounded primitives (`src/client/world`, `src/client/view/Models.luau`); no
  third-party models or textures.
- Scenery palette, seed and densities: `src/shared/config/Scenery.luau`.
- Bugs are round, with big eyes and squash and stretch. Defeated enemies burst into pollen sparkles.
- UI colours and font: `src/client/ui/Theme.luau` (cream, cocoa, honey, berry, leaf; Fredoka One).

## Audio (`src/shared/config/Audio.luau`)

Played with `AudioPlayer` wired to one `AudioDeviceOutput`. Voices are created once and reused, with a
minimum gap and slight pitch variation for sounds that repeat many times a second. All assets come from the
libraries Roblox licenses for experiences: APM Music for music and stingers, Pro Sound Effects for effects.
Volumes were levelled from each recording's measured peak.

Music has one track for the hub and one for runs, crossfaded, and lowered during the cinematic and the
run summary.

## 3D meshes, lobby and run entry

- Bugs, the boss and most props are AI-generated textured meshes. Their asset ids, sizes and
  offsets live in `src/client/view/MeshAssets.luau`; `MeshLibrary` downloads them once at boot and
  the ellipsoid models remain as a fallback if any of them fails to load.
- The mesh and texture assets are owned by the creator's user account while the game belongs to a
  group, so the experience needs an explicit `Use` grant for each of them (Creator Hub → game →
  Configurations → Permissions, or `PATCH /asset-permissions-api/v1/assets/permissions`). Without it
  every mesh fails and the fallback models show up. The 48 current assets are granted; **grant any new
  id added to `MeshAssets.luau`**.
- Textured meshes ignore `Part.Color`, so edible things are marked only by the ground ring.
- The play area uses `LeafyGrass` with a few `Grass` patches: terrain grass blades hide small food.
- Golden variants (2.5% of non-pollen spawns) are decided by the server and are worth six times more.
- Hub: flower portal, stepping-stone path, a showcase of every form (locked ones as silhouettes) and
  wandering critters.
- Entry: the bug leaps into the portal, a circular wipe covers the screen while the arena is built,
  and the camera swoops down as the bug drops in. The server is only told the arena is ready once
  the screen is covered.
