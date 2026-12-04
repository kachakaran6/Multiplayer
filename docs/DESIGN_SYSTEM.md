# Design System — Premium Paper & Tactile 3D (Flutter)

## Design Direction
A cohesive editorial stationery and physical tabletop board-game aesthetic:
- **Paper-inspired surfaces** with subtle, almost imperceptible procedural grain (`paperGrainOpacity` 0.015–0.025) and clear contrast.
- **Tactile 3D controls** across every theme: layered top highlight edge, dimensional face, crisp bottom rim, and paired ambient + key shadows that physically depress on tap.
- **Typographic hierarchy & whitespace**: avoid wrapping every element inside repetitive cards; use editorial headings, clean rules/dividers, and tabular numerals for room codes, stats, and rankings.
- **Restraint**: zero neon glows, zero random gradients, zero decorative clutter.

## Theme Matrix (Each supports Light, Dark, and System)
| Theme | Light | Dark |
|---|---|---|
| **Ivory Editorial** (`ivoryEditorial`) | Warm ivory paper (`#FAF6EE`), linen secondary (`#F2ECE0`), ink (`#1C1917`), muted terracotta (`#8F472E`) | Warm vellum-espresso (`#181512`), dark linen (`#221E1A`), parchment ink (`#F0EAE0`), warm terracotta (`#D4896A`) |
| **Graphite Press** (`graphitePress`) | Warm proof-sheet paper (`#ECECE7`), slate plate (`#E1E1DB`), press charcoal (`#17191D`), brass ink (`#6E582C`) | Deep graphite (`#111317`), carbon plate (`#191C22`), soft off-white (`#EEEBE4`), restrained brass (`#C5A667`) |
| **Soft Clay** (`softClay`) | Sun-warmed clay/stone (`#F2E9DF`), sand surface (`#EAE0D3`), umber ink (`#231D18`), sienna (`#BF5534`) | Kiln-fired clay (`#1C1714`), dark stone (`#26201B`), soft bone (`#F4ECE2`), warm sienna (`#E07856`) |

## Semantic Material & Depth Tokens (`AppThemeTokens`)
- Surfaces: `background`, `primarySurface`, `secondarySurface`, `paperSurface`, `raisedSurface`, `recessedSurface`
- Strokes & Ink: `border`, `borderStrong`, `divider`, `textPrimary`, `textSecondary`, `textDisabled`
- Brand & Game: `accent`, `accentForeground`, `secondaryAccent`, `playerX`, `playerO`, `win`, `draw`, `success`, `warning`, `danger`, `info`
- Physical Depth: `shadowAmbient`, `shadowKey`, `highlightEdge`, `elevationFlat`, `elevationRaised`, `elevationFloating`, `buttonDepth`, `paperGrainOpacity`
- Geometry & Spacing: `radiusXs`, `radiusSm`, `radiusMd`, `radiusLg`, `radiusPill`, `space1`–`space8`
- Typography: `displayStyle` (editorial serif), `headlineStyle`, `titleStyle`, `bodyStyle`, `labelStyle`, `captionStyle`, `codeDisplayStyle` (wide-tracked tabular)
- Motion: `fastDuration`, `normalDuration`, `expressiveDuration`, `standardCurve`, `emphasizedCurve`

## 3D Button System (`AppButton` & `AppIconButton`)
- Variants: `primary`, `secondary`, `outline`, `destructive`, `icon`, `gameAction`
- States: default (elevated), hover (subtle lift), pressed (physical vertical depression), disabled, loading, focused.
- Minimum touch target: `48 × 48` logical pixels (`44` min height for compact `sm` chips inside generous hit boxes).
