## Unreleased

**Breaking.** The extensions were reorganised like `gmana`'s: one name per
concept, and nothing Flutter already provides. `package:gmana_flutter/extensions.dart`
still exports every extension; only imports of `src/extensions/` paths change.

- Sources moved into `src/extensions/{context,controller,painting,theme,time,widget}/`.
- `ColorMath` and `ThemeModes` are no longer exported: every operation they
  offered is on `ColorX`, `StringColorX`, `ThemeModeX`, or `StringThemeModeX`.
- `Breakpoint` owns the breakpoint logic (`Breakpoint.fromWidth`,
  `Breakpoint.resolve`); `BoxConstraintsX` and `BuildContextResponsiveX`
  delegate to it, so the same check gives the same answer on every receiver.

### Added

- `String.toColorOrNull()`.
- `Breakpoint.fromWidth(width)` and `Breakpoint.resolve(...)`.

### Changed

- `BoxConstraints.isDesktop` and `Breakpoint.isDesktop` / `BuildContext.isDesktop`
  disagreed for widescreen widths. All three are now exclusive: `isDesktop` is
  desktop only; use `isAtLeastDesktop` for desktop and wider.

### Migration

| Old | New |
| --- | --- |
| `ColorMath.tryParseHex(s)` | `s.toColorOrNull()` |
| `ColorMath.mix(a, b)`, `darken(c)`, … | `a.mix(b)`, `c.darken()`, … (`ColorX`) |
| `ThemeModes.fromKey(k)` | `k.toThemeMode()` |
| `ThemeModes.getKey(m)`, `getLabel(m)`, `getIcon(m)` | `m.toKey()`, `m.toLabel()`, `m.toIcon()` |
| `ThemeModes.getLabelFromKey(k)`, `getIconFromKey(k)` | `k.toThemeLabel()`, `k.toThemeIcon()` |
| `ThemeModes.next(m)`, `nextKey(k)` | `m.next()`, `k.nextThemeKey()` |
| `ThemeModes.isKnownKey(k)` | `k.isThemeKey` |
| `ThemeModes.all`, `getThemeKeys()` | `ThemeMode.values`, `ThemeMode.values.map((m) => m.toKey())` |
| `ThemeModes.resolveBrightness(m, platformBrightness: b)` | `m.resolveBrightness(b)` |
| `constraints.resolve(...)` | `constraints.responsive(...)` (same name as `context.responsive`) |
| `constraints.deflate(EdgeInsets)` (extension) | Flutter's `BoxConstraints.deflate` (it always won) |
| `AnimationX.isAnimating` | Flutter's `Animation.isAnimating` |
| `TimeOfDayX.compareTo`, `isBefore`, `isAfter`, `isAtSameTimeAs` | Flutter's `TimeOfDay` members of the same name |
| `time.clampTo(min, max)` | `time.coerceIn(min, max)` (gmana `ComparableX`) |
| `time.toCustomString()` | `time.to12HourString()` |
| `style.orDefault` (`TextStyle?`) | `style.orEmpty` |
| `style.map(f)` (`TextStyle?`) | `style.letOrNull(f)` (gmana `ObjectNullableX`) |

`coerceIn` and `letOrNull` come from `package:gmana`, which
`package:gmana_flutter/gmana_flutter.dart` re-exports. Code that imports only
`package:gmana_flutter/extensions.dart` also needs `package:gmana/extensions.dart`.

## 0.0.12 - 2026-11-15

`gmana_flutter` now contains the code of `gmana_flutter_extensions`,
`gmana_form`, and `gmana_spinner` instead of depending on them. Those packages
are discontinued. It depends on and re-exports `gmana`, so one import covers
the whole toolkit.

### Migration

Replace the old dependencies with `gmana_flutter` and update imports:

| Old import | New import |
| --- | --- |
| `package:gmana_flutter_extensions/gmana_flutter_extensions.dart` | `package:gmana_flutter/extensions.dart` |
| `package:gmana_form/gmana_form.dart` | `package:gmana_flutter/form.dart` |
| `package:gmana_spinner/gmana_spinner.dart` | `package:gmana_flutter/spinner.dart` |

`package:gmana_flutter/gmana_flutter.dart` exports all three, plus `gmana`.

### Added

- Topic libraries `extensions.dart`, `form.dart`, and `spinner.dart`.
- `package:gmana_flutter/gmana_flutter.dart` re-exports `package:gmana`, except
  the functional `State` monad, which clashes with Flutter's `State`. Import
  `package:gmana/functional.dart` with a prefix to use it.
- The form toolkit from the unreleased `gmana_form` work: `GForm`,
  `GFormController` (submit with loading and duplicate-submit protection,
  focus management, `errorOf`/`errors`, dirty tracking, `setText`), named
  field binding, `GTextFormField` presets, `GValidators` and
  `combineValidators`, and the `GCheckboxField`, `GSwitchField`,
  `GDropdownField`, and `GDateField` widgets.
- The example app has pages for the Flutter extensions, form fields, and
  loading spinners, replacing the three separate example apps.
- `GFormController.unregister(name)` removes a field, such as a conditional
  one that was hidden, from `values()`, `textValues()`, `errors()`, `isDirty`,
  and `validate()`. Fields stay registered when their widget leaves the tree.

### Changed

- **Breaking:** `GFormSubmitButton` renders a `GButton`. It takes `label`
  instead of `child`, and accepts `variant`, `size`, `icon`, and `fullWidth`.
  `GFormSubmitButton.text(...)` is now `GFormSubmitButton(...)`, and `style`,
  `loadingColor`, and `loadingSize` are gone. The loading indicator is
  `GButton`'s spinner.
- **Breaking:** `GValidators.numeric` and `GValidators.range` parse with
  `NumberValidator`, so `NaN` and `Infinity` are rejected.
- **Breaking:** `GPasswordField` and `GTextFormField.password` default to
  `PasswordValidationConfig.balanced`, the policy the `Password` value object
  uses. Previously they used the strong package default, so the field could
  accept a password (for example one with non-ASCII letters) that made
  `Password(...)` throw, or reject one `Password` accepts (three of the four
  character classes). Pass `validationConfig: PasswordValidationConfig.strong()`
  to keep the old policy.
- **Breaking:** `GFormController.reset()` restores the pristine baseline: text
  fields go back to their initial text (or the text at the last
  `markPristine()`) instead of being cleared, typed fields go back to their
  registered or last-pristine value, and stale error text is cleared.
  Afterwards `isDirty` is `false`. Call `clearText` for each field to empty
  it instead.
- **Breaking:** `GFormController.validate()` returns `true` when no `Form` is
  mounted and every validator passes; before, it always returned `false`
  without a mounted form. It also runs the text validators bound with
  `bindTextValidator`, so it agrees with `errors()` and `hasErrors`, including
  for fields whose widget is not mounted.
- `GFormController.isDirty` and `isFieldDirty` cover typed fields such as
  checkboxes and dropdowns, not only text, and `markPristine()` rebaselines
  them.
- Number fields (`GNumberField`, `GTextFormField.number`) ignore an edit that
  would not leave a number or the start of one, keeping the previous text.
  Before, a decimal or signed field was emptied by a second `.` or `-`, or by
  pasting text such as `1,234`. An integer field without negatives also
  rejects such an edit now, rather than dropping the stray characters.
- `GTextField`'s password toggle is the shared `VisibilityToggle`: it shows
  the "visibility" icon while the text is hidden, matching the form password
  fields, and has a tooltip. The clear button has a "Clear" tooltip.
- `GAvatar` derives initials with `String.initials`, and `GSearchField`
  debounces with `Debouncer`, both from `gmana`. A `GSearchField` with a zero
  `debounceDelay` now reports every change immediately. `GSearchField` no longer
  re-runs a search when only the selection or focus changes.

### Removed

- **Breaking:** `GSubmitButton`. Use `GButton(label: ..., isLoading: ...)`, or
  `GFormSubmitButton` inside a `GForm`.
- **Breaking:** `form.dart` no longer re-exports the confirm-password
  validator classes. They come from `gmana`, which `gmana_flutter.dart`
  re-exports; with only `form.dart`, import `package:gmana/validation.dart`.

## 0.0.11 - 2026-10-13

### Removed

- **Breaking:** removed the deprecated `GSpacing.vSpace`, `GSpacing.hSpace`,
  `SizedBoxHeight`, and `SizedBoxWidth` (use `GGap.vertical` / `GGap.horizontal`),
  `fromLocale` and `toLocale` (use `formatLocale` / `parseLocale`),
  `lighten` and `darken` (use `color.lighten()` / `color.darken()`),
  `StarRatingBar` (use `GStarRatingBar`), and legacy library paths under
  `lib/colors/`, `lib/design_system/`, `lib/utils/`, and `lib/widget/`.

### Changed

- **Breaking:** `GResponsiveBuilder` now defaults to the shared breakpoints,
  `Breakpoints.tablet` (730) and `Breakpoints.desktop` (1200), instead of 600
  and 1024, so it agrees with `context.breakpoint`. Pass `mobileBreakpoint: 600,
  tabletBreakpoint: 1024` to keep the previous behaviour.
- **Source files moved under `lib/src`.** Import
  `package:gmana_flutter/gmana_flutter.dart`.
- Removed the dependency on `gmana`. Nothing from it was re-exported; if you
  relied on it arriving transitively, depend on `gmana` directly.
- `fromLocale` → `formatLocale` and `toLocale` → `parseLocale`. The old names
  remain as deprecated aliases.
- Re-exported names follow `gmana_flutter_extensions` and `gmana_form`:
  `ColorMath`, `ThemeModes`, `IconDataCodec`, `GTextFormField`, and the
  extensions renamed to the `…X` convention.

### Deprecated

- `lighten()` and `darken()` top-level functions — use `color.lighten(amount)`
  / `color.darken(amount)` from `gmana_flutter_extensions`.
- `SizedBoxHeight`, `SizedBoxWidth`, `GSpacing.vSpace`, and `GSpacing.hSpace` —
  use `GGap.vertical` / `GGap.horizontal`.

## 0.0.10 - 2026-08-07

### Added — design tokens

- `GRadius`: corner-radius scale (`xs`…`xl`, `pill`) plus `all`, `top`,
  `bottom`, `start`, `end`, `shape`, and `outlinedShape` builders. Widgets no
  longer need to hard-code literal radii.
- `GMotion`: duration tokens (`xfast`…`xslow`) and curve tokens (`standard`,
  `enter`, `exit`, `emphasized`).
- `GTone` / `GToneScheme`: a semantic intent vocabulary (`neutral`, `primary`,
  `info`, `success`, `warning`, `error`) that resolves to accent/container
  colors. This is what finally puts the existing `GColors` semantic tokens to
  work. Light mode uses the hand-tuned `*Container` tokens; dark mode derives
  a tint instead, because the light containers are unreadable on a dark
  surface.
- `GSpacing.paddingOnly` and `GSpacing.paddingDirectional` (RTL-aware).

### Added — widgets

- `GTag`: compact status pill. Distinct from Material's `Badge` (which
  overlays a child) and `Chip` (which carries selection affordances).
- `GAvatar`: image → initials → icon fallback chain, with a stable
  per-name tint via `GAvatar.tintFor`, optional badge slot, and square mode.
- `GBanner`: inline alert. Lighter than `MaterialBanner`, which is
  scaffold-owned and full-bleed. Supports title, actions, and dismissal.
- `GEmptyState`: icon/illustration + title + message + action placeholder.

### Changed — existing widgets (additive parameters)

- `GButton`: `GButtonSize` presets (`small`/`medium`/`large`), `trailingIcon`,
  and `tooltip`.
- `GCard`: `showBorder` (draw the theme outline without naming a color),
  `onLongPress`, and `semanticsLabel`.
- `GAppBar`: `showBackButton`, `titleWidget`, `bottom` (counted in
  `preferredSize`), `elevation`, and `toolbarHeight`.
- `GListTile`: `subtitle`, `trailing`, `showChevron`, `enabled`, `selected`,
  `iconColor`, and `contentPadding`.
- `GTextField`: `minLines`, `helperText`, `maxLength`, `focusNode`,
  `autofocus`, `readOnly`, `inputFormatters`, `textCapitalization`, `onTap`,
  and `autofillHints`.
- `GStarRatingBar`: `onRatingChanged` makes the bar interactive, with
  half-star precision when `enableHalfStar` is on. It stays read-only when
  the callback is null.

### Behaviour notes

- `GButtonVariant` gained a `danger` value. Additive for callers that only
  construct buttons, but an exhaustive `switch` over the enum in your own
  code will now need a `danger` arm.
- `GAppBar`'s synthesized back button now calls `Navigator.maybePop()` instead
  of `pop()`, so it no longer throws on a root route. It also gained the
  standard back-button tooltip.
- `GListTile` no longer renders an empty `Text` widget when `label` is blank.

## 0.0.9 - 2026-04-24

- compatibility: re-export spinner widgets from the new `gmana_spinner` package.
- internal: update `GElevatedButton` to use `GWaveDotSpinner` from `gmana_spinner`.
- breaking: remove old direct spinner forwarding files; use the canonical
  `g_dot_spinner.dart`, `g_wave_dot_spinner.dart`, and `g_bar_wave_spinner.dart`
  paths from `gmana_spinner`.

## 0.0.8 - 2026-04-23

- breaking: make `registerErrorHandlers` opt into custom error UI instead of replacing `ErrorWidget.builder` by default
- feat: add `GStarRatingBar` as the canonical prefixed rating widget and deprecate `StarRatingBar`
- feat: expand `GFieldConfig` with common `TextFormField` options for focus, decoration, validation mode, save/submit callbacks, text style, and line constraints
- polish: remove corrupted source comment separators from Flutter extension and color helper files
- breaking: rename canonical spinner widgets to `GCircularSpinner`, `GLinearSpinner`, and `GWaveSpinner`
- breaking: remove deprecated spinner aliases and add widget tests for the public form/spinner surface
- breaking: require Flutter 3.29 or newer to match the package's Dart SDK and modern Flutter API usage
- breaking: remove the duplicate `ResponsiveContext.screenSize` extension member; use `ContextExt.screenSize` instead
- polish: expand the main `gmana_flutter.dart` export surface for design tokens, responsive/context helpers, icon serialization, locale helpers, and string/time extensions
- doc: refresh README examples so the primary import and color APIs are copy-pasteable

## 0.0.7

- doc: update README.md

## 0.0.6

- doc: add dart doc

## 0.0.5

- Add TextForm validation

## 0.0.4

Refactor form field structure and add new field components with validation

## 0.0.3

- Add ColorExtensionExampleApp and enhance theme mode functionality
- Introduced ColorExtensionExampleApp to demonstrate color manipulation features.
- Updated theme mode handling in ThemeModeExampleApp to use named routes.
- Added MaterialColor creation method in ColorService for better color management.
- Refactored theme mode service to include methods for retrieving theme keys and converting ThemeMode to keys.

## 0.0.2

- Update color extension methods for improved hex conversion and opacity handling

## 0.0.1

- Initial release.
