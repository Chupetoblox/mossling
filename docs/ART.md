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
