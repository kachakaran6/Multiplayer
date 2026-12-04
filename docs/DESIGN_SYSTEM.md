# Design System — Flutter

## Design quality bar
The app must feel like a crafted gaming product. Avoid generic CRUD/dashboard layouts, default Material styling, oversized empty cards, random gradients, inconsistent radii, arbitrary colors and decorative clutter.

Use Flutter's theme system and a centralized semantic token layer. Material 3 can provide accessibility and component foundations, but customize it heavily. Do not use unmodified default widgets as final UI.

## Theme matrix
| Theme | Light | Dark |
|---|---|---|
| Minimalist | Warm/cool neutral canvas, crisp surfaces, one controlled accent | Deep neutral canvas, layered surfaces, restrained accent |
| Chunky 3D | Bright tactile surfaces, visible depth, bold but readable contrast | Deep tactile surfaces, raised layers, controlled shadows |
| Aurora | Misty surfaces, subtle aurora accents, calm contrast | Midnight surfaces, restrained aurora blends, selective luminous accents |

## Third theme rationale: Aurora
Aurora gives the product a distinctive premium gaming identity without forcing every user into a loud arcade aesthetic. Keep the gradient limited to selected hero/brand moments. Body text and game board remain highly legible.

## Tokens
Define semantic tokens for:
- `background`, `surface`, `surfaceElevated`, `surfaceSubtle`
- `textPrimary`, `textSecondary`, `textDisabled`
- `border`, `divider`
- `accent`, `accentForeground`
- `success`, `warning`, `danger`, `info`
- `playerX`, `playerO`, `win`, `draw`
- `focus`, `overlay`
- `shadowSoft`, `shadowStrong`
- `radiusXs`, `radiusSm`, `radiusMd`, `radiusLg`, `radiusPill`
- `space1` through `space8`
- typography roles: display, headline, title, body, label, caption
- motion: fast, normal, expressive, standard curve, emphasized curve

Do not bind semantic meaning directly to a particular hue. X/O must remain distinguishable through label/shape as well as color.

## Typography
- Choose one highly legible family with complete Latin glyph coverage and weights.
- Use a clear hierarchy and consistent line heights.
- Avoid overly futuristic display fonts for body copy.
- Use tabular numerals for stats, scores and rankings where supported.
- Test at larger system font sizes.

## Shared component catalogue
Required:
- Primary, secondary, tertiary, destructive and icon buttons.
- Text input, OTP input, code input.
- App bar and bottom navigation.
- Game tile.
- Player identity row and avatar.
- Room code panel with copy/share.
- QR panel.
- Player waiting slot.
- Connection status indicator.
- Tic Tac Toe board and cell.
- Turn indicator.
- Result banner.
- Leaderboard row.
- Match history row.
- Stat metric.
- Modal, bottom sheet, snackbar/toast.
- Skeleton, loading, empty, error and offline states.

Each component must define:
- Anatomy and intended use.
- Sizes.
- Variants.
- Default/hover/focus/pressed/disabled/loading/error states as relevant.
- Light/dark tokens for all three themes.
- Accessibility labels and minimum hit area.

## Theme implementation rules
- Theme selection and brightness selection are independent.
- Persist both.
- Use `ThemeExtension` or an equivalent typed token system.
- Avoid scattered `if (isDark)` color logic in widgets.
- No direct color literals inside feature screens except documented game-state visualization tokens.
- Add a developer theme gallery screen to inspect all components in all six combinations.
- Add golden tests for key shared components and screens.

## Screen composition
Home:
- Brand/header area, profile entry, theme-aware surface.
- One clear Tic Tac Toe game entry.
- Primary Create Room action.
- Secondary Join with Code and Scan QR.
- Stats/leaderboard visible but not competing with Play.
- Do not show disabled cards for future games.

Room:
- Prominent room code, copy/share, QR.
- Two player slots and waiting feedback.
- Cancel action.
- Clear connection state.

Gameplay:
- Player identities and turn status.
- Board centered and sized to screen.
- Large cell targets.
- Minimal chrome.
- Clear leave/menu affordance.
- Avoid layout shift when state changes.

Result:
- Clear result hierarchy.
- Brief satisfying motion.
- Rematch primary action.
- New room and home secondary actions.
- Signup prompt only for guests and never as a blocking modal.

## Motion and haptics
- Button press: 90–140 ms response.
- Screen transition: 180–260 ms, unless platform convention suggests otherwise.
- Board mark: short scale/fade or draw animation, no long delay.
- Win: brief line highlight and subtle celebration; respect reduced motion.
- Use haptics sparingly and provide a setting.
- Never animate every element continuously.

## Package selection policy
Use maintained Flutter packages only after checking:
- Current Flutter/Dart compatibility.
- Maintenance and recent releases.
- License.
- Platform support.
- Bundle size and transitive dependency impact.
- Accessibility support.
- Whether Flutter SDK already provides the capability.

Candidate categories (choose and pin versions during implementation):
- State management: Riverpod.
- Navigation: GoRouter.
- HTTP: Dio.
- Socket.IO client: maintained Socket.IO Dart client compatible with selected server version.
- Secure storage: flutter_secure_storage.
- Local preferences: shared_preferences.
- QR generation: qr_flutter or a maintained alternative.
- QR scanning: mobile_scanner or maintained alternative.
- Deep links: app_links or maintained alternative.
- Animations: Flutter built-ins first; use Rive/Lottie only for a clear, measured need.
Do not add a package just because it is popular. Record package decisions in an ADR.
