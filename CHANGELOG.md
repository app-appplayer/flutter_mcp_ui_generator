## [0.8.0] - 2026-12-23

MCP UI DSL 1.5. The README lists what changed from 1.4 for an author.

### Added
- `positioned` and `animatedPositioned` builders take `start` and `end`,
  the sides that follow the text direction (spec 12 §12.8.2).
- Builders for the application and page settings that had none.
  `ApplicationBuilder`: `lifecycle`, `templates`, `permissions`, `channels`,
  `sync` (15 §15.2.3), `responsive` (14 §14.1.3) and `breakpoints`
  (14 §14.1.2). `PageBuilder`: `lifecycle`, `themeOverride`, `responsive`,
  `validation`, `on`, `onOrientationChange` and `lockOrientation`.
- `segmentedControl` builders take `labelStyle` (02 §2.6.19).
- Declared resources (spec 03 §3.5.6): `PageBuilder.resources` and
  `ApplicationBuilder.resources` take the declarations by name,
  `MCPUIJsonGenerator.declaredResource(uri:, subscribe:, onUpdate:,
  onError:)` writes one, and `MCPUIJsonGenerator.refreshResource(name)`
  writes the action that reads one again (04 §4.5).
- `MCPUIJsonGenerator.withCancellation(action, {id, onCancel})` — marks a
  group of actions, a client action or a resource read as one a `cancel` may
  end
  (spec 04 §4.15).
- Builders take `on`, `delegate`, `offlineBehavior`, `offlineTooltip` and
  `offlineFallback`; `offlineWrapper` has a builder.
- `MCPUIJsonGenerator.withRequestTiming(category, timing)` — marks a declared
  permission category with when it is asked for (spec 08 §8.4.2).
- `MCPUIJsonGenerator.withConfirmation(action, {message})` — marks a client
  action to be confirmed by the host before it is performed (spec 04 §4.12):
  `confirmMessage` with a sentence, `requireConfirmation` without one.
- `networkPermissions(websocket:)` and `systemPermissions(clipboard:,
  notification:, microphone:)` — the categories a declaration may hold.
- README: what 1.5 means for an author — `onError` on client actions
  (`UNSUPPORTED` where the host supplies no operation), confirmation as the
  host's window (`CANCELED` when declined), and no label invented by the
  runtime.

### Fixed
- `clientClipboardAction` writes `params.action` and `params.content`, and
  `clientSaveFile` writes `fileName` (spec §4.12.3, §4.12.7). They wrote
  `operation`, `value` and `defaultName`, which no runtime read.
- `clientStorageGetAction(binding:)` writes `bindResult`; it wrote a field no
  runtime read.

### Changed
- `clientClipboardAction`, `clientWriteFile` and `clientSaveFile` take any
  JSON value as the content; an object or an array is written as JSON (spec
  §4.12.3).
- Depends on `flutter_mcp_ui_core` ^0.8.0.

## [0.7.4] - 2026-12-22

### Added
- `clientReadFile` takes `offset` and `length` (byte range, text or
  `base64`); `clientHttpRequest` takes `responseType` (spec 1.4 §4.12.2,
  §4.12.5).

### Changed
- Depends on `flutter_mcp_ui_core` ^0.7.7 and `mcp_bundle` ^0.4.17.

## [0.7.3] - 2026-12-15

### Added
- Builders for `trend`, `linearGauge`, `xyPlot` and `spectrum`, and the new
  plotting parameters of `chart`, `graph` and `gauge` (spec 1.4
  §10.2.2–§10.2.7, §10.33–§10.36), generated from the widget registry.

### Changed
- Depends on `flutter_mcp_ui_core` ^0.7.3.

## [0.7.2] - 2026-12-02

### Fixed
- A builder parameter for a property of several types takes any of them.
  It was typed by the first listed type, so `numberField(thousandSeparator:)`
  took only `bool` and `button(size:)` / `card(elevation:)` / `icon(size:)`
  only `String`, though the spec accepts a separator string and a number.
- Every input-widget builder takes the §2.6.0 shared rows — `binding`,
  `value`, `enabled`, `onChange`. The schema adds them to each input widget;
  the builders left them out, so `numberField(value: …)` or
  `slider(binding: …)` did not compile (`button`, `iconButton`, `form` and
  `radio` keep their own fields, as in the schema).

### Changed
- `flutter_mcp_ui_core` floor raised to `^0.7.1`.

## [0.7.1] - 2026-12-02

### Changed
- `mcp_bundle` floor raised to `^0.4.16` (expression integer literals are integers).

## [0.7.0] - 2026-11-30

### Breaking
- `BundleUiWriteAdapter.fromDefinition` no longer puts the definition's
  `version` into `manifestMetadata`: that field is the DSL version, the
  manifest's is the application's release number (spec §11.6.2). The caller
  supplies the release number when it builds the `BundleManifest`.
- Widget builders regenerated from the 1.4 spec: `pageView` and `scrollView`
  take `physics` (was `scrollPhysics`), and `kanban` takes `height`. Documents keep accepting the legacy
  `scrollPhysics` spelling at runtime.
- `MCPUIWidgetBuilders` writes a dotted property (`options_legend_position`)
  into the object it names (`options: {legend: {position: …}}`), merged with
  an `options` map passed whole. It emitted a flat `'options.legend.position'`
  key no runtime reads.
- List-item fields (`columns[].key`, `data.datasets[].data`, `markers[].id`, …)
  are no longer builder parameters; they describe the items of the list
  parameter and are listed in the builder's dartdoc. Several were `required`
  (`dataTable` demanded `columns___key` and `columns___label`, `chart`
  demanded `data_datasets___data`) and each was emitted under a key nothing
  reads.
- `chart` and `graph` builders take the value axis, join, marker and
  reference settings of spec §10.2.1.
- `MCPUIJsonGenerator.text` (and `i18nText`) put the string in `text`, the
  canonical field (spec §2.5.1). They wrote the legacy alias `content`;
  runtimes still accept it, so existing documents keep rendering.

### Changed
- `version` parameters of `MCPUIJsonGenerator.application`,
  `ApplicationBuilder` and `PageBuilder.version` are documented as the DSL
  version the definition targets (e.g. `MCPUIDSLVersion.current`).
- `flutter_mcp_ui_core` floor raised to `^0.7.0`; `mcp_bundle` to `^0.4.14`.
- README and examples pass the DSL version (`'1.4'`) as the application
  `version` (they passed a release-number-shaped `'1.0.0'`).

## [0.6.4] - 2026-09-28

### Changed
- `MCPUIJsonGenerator.textStyle` emits line height as `lineHeight`, the
  canonical name in spec 1.4 (§5.4.2: below 16 a multiplier, 16 and above
  px). It takes a `lineHeight` argument; `height` is deprecated — still
  accepted, and written as `lineHeight` (the same multiplier below 16,
  converted to px when `fontSize` is given), so generated documents no longer
  carry the legacy name (§17.3.2).
- Requires `flutter_mcp_ui_core` ^0.6.7 and `mcp_bundle` ^0.4.10.

## [0.6.3] - 2026-08-23

### Added — `JsonGenerator.locationAction` (UI DSL §4.25)

- Emits the `location` action. `precision` defaults to `coarse` and rejects
  anything but `coarse` / `fine`: the value is a ceiling the host honours, so a
  spelling nobody recognises must fail where it is written rather than quietly
  widen at the other end.
- No continuous form is emitted, because §4.25 defines none.


### `MCPUIJsonGenerator.paymentAction` (DSL §4.24)

Emits `{type: 'payment', itemId, …}` with optional `seller`, `amount`,
`onSuccess` and `onError`. There is no provider or address parameter, because
a document does not choose them — the host assembles the address.

`seller` is omitted where the receiving party is not the document's to name (a
device-served document, where the host verifies the device instead). `amount`
is for customer-priced items only and is rejected here when it is not
positive — a price of zero caught at build time beats one caught at checkout.

## [0.6.2] - 2026-08-11

### `identityAction` — the one shape in §17.2.2 this package could not emit

`identityPromoteAction` / `identityReleaseAction` emit the dotted spellings.
§17.3.4 makes the grouped form (`{"type": "identity", "action": "promote"}`)
the canonical one, and a caller wanting it had to hand-write the map.

### Regenerated builders

`widget_builders.g.dart` had not been regenerated since the registry declared
`dataTable.onCellEdit` and `tree.onDrop`, so neither was emittable, and four
parameter types had drifted from their declared shapes.

## [0.6.1] - 2026-08-07 — the sound and media actions are emittable

`17_Naming.md §17.2.2` gained six action types and this package emitted none of
them, so a caller wanting a sound had to hand-write the map. Added:
`soundPlayAction` · `soundStopAction` · `mediaPlayAction` · `mediaPauseAction` ·
`mediaToggleAction` · `mediaSeekAction`.

`drift_audit` §I checks this: every action the spec declares must be reachable
from the generator, or a bundle that needs it drops to raw maps.

## [0.6.0] - 2026-08-05 — builders regenerated against spec 1.4.1

The registry gained 330 properties and lost three legacy spellings, and the
builders are generated from it, so both sides move together. What a caller
sees:

- **`otpInputBuilder` emits `onComplete`, not `autoSubmit`.** §17.1.4 spells
  callbacks `on` + PascalCase, so the old name left the canonical surface;
  a runtime still accepts it, and a document *generated* here now carries the
  spelling the registry declares. This was the one place the rename had not
  reached — the generated file still emitted `autoSubmit` after the spec and
  runtime had both moved.
- **Promoted properties are reachable as named arguments** — `inkWell`'s
  splash / hover / focus colours, `tabBar`'s indicator set, `tooltip`'s
  `preferBelow` / `showDuration`, `listItem`'s `dense` / `tileColor`, and the
  rest of the 330. Before this a caller had to drop to a raw map for any of
  them.
- **`linear.distribution` and `qrCode.errorCorrection` take the canonical
  values only** (`spaceBetween` …, `low` / `medium` / `quartile` / `high`).

No API removals; every existing builder keeps its signature.

## [0.5.1] - 2026-08-03 — builders regenerated

Picks up the spec 1.4 registry fixes in `flutter_mcp_ui_core 0.5.1`: `lazy`
gains the properties its duplicate definition had been hiding, and
`graph.data` / `markdown.text` accept the binding their truncated entries
denied. The floor stays `^0.5.0` and the builder API is unchanged.

Three action types §17.2.2 registers had no builder: `submitAction()` (§4.22),
`eventAction()` (§4.23) and `permissionAction()` — the canonical grouped
`{type: "permission", action: "revoke"}` form, where `permissionRevokeAction()`
emits the §17.3.4 legacy dotted spelling.

`example/pubspec_overrides.yaml` is no longer tracked, so it stops shipping in
the archive — `0.5.0` published it by accident.

## [0.5.0] - 2026-08-03 — Builders for spec 1.4 (134 → 158)

### Fixed

`generator_codegen` was pinned to spec 1.3 while the spec moved on, so every
1.4 widget was missing from this package **by construction** rather than by
omission — including the Composition Profile's `view`, absent since 1.4
landed. The tool now takes `--spec-version` and defaults to the current spec.

### Added

- **24 widget builders**: `accordion` `barcode` `breadcrumb` `combobox`
  `contextMenu` `dateTimePicker` `diffViewer` `fileInput` `gantt` `kanban`
  `link` `menu` `multiSelect` `otpInput` `pagination` `pdfViewer` `popover`
  `qrCode` `resizable` `richTextEditor` `spreadsheet` `splitter` `view`
  `voiceInput`.
- **`identityPromoteAction` / `identityReleaseAction`** (spec §8.9.3). Neither
  takes credentials nor returns any; the closed `outcome` vocabulary is what
  lets a document tell `declined` from `unavailable` — one invites a second
  try, the other must stop asking.
- **`origin(connectionId)`** (spec §1.9). Takes an id rather than a sealed
  enum, because the primitive is deliberately open.

### Changed

- `applicationConfig` / `pageConfig` are marked `@Deprecated`. They return
  `ApplicationConfig` / `PageConfig`, which are themselves deprecated in favour
  of the typed `ApplicationDefinition` / `PageDefinition`. Kept rather than
  removed — they are public API, and moving is the caller's decision.
- README rewritten against the real API: the Quick Start called
  `MCPUIJsonGenerator.application(metadata:)` with no `title`/`version`/
  `routes`, passed a `ThemeDefinition` where a `Map` is required, and used
  `text(value:)` — none of it compiled.

### Changed (build)

- Generated file now carries `// ignore_for_file: non_constant_identifier_names`.
  Nested array properties keep their spec path in the parameter name
  (`markers[].color` → `markers___color`), which is how a caller sees which
  nested field it fills; renaming them would break every caller.
- `flutter_mcp_ui_core ^0.4.1 → ^0.5.0`, `mcp_bundle ^0.4.0 → ^0.4.9`.


## [0.4.1] - 2026-05-23 — common widget property fanout (spec 1.3.4) + mcp_bundle 0.4.0 cascade

### Changed (cascade)
- `mcp_bundle` caret bumped from `^0.3.0` to `^0.4.0`. The downstream `UiSection.pages` field switched to `Map<String, PageDefinition>`. `BundleUiWriteAdapter` now hands the in-memory `List<PageDefinition>` it builds to the new `UiSection.fromPagesList` factory, so existing caller code stays unchanged.
- `flutter_mcp_ui_core` caret bumped to `^0.4.1` (mcp_bundle cascade).

### Added
- Every `MCPUIWidgetBuilders.<widget>` static builder gains optional `click` and `tooltip` typed parameters (spec 1.3.4 §2.2). Sourced from `specs/mcp_ui_dsl/spec/1.3/widgets/_common.yaml` and merged by the generator codegen into every widget's parameter set; a widget-declared same-named property still wins. Bundles that omit `click` / `tooltip` are unaffected — additive.

## [0.4.0] - 2026-05-03 - Spec ↔ implementation alignment (1.3.3)

- `MCPUIWidgetBuilders` (`widget_builders.g.dart`) — generated 1:1 from yaml so every spec widget has a builder.
- Action helpers added — `parallelAction` / `sequenceAction` / `cancelAction` / `notificationAction` / `animationAction` / `dialogAction` / `permissionRevokeAction` / `clientClipboard` / `clientNotification` / `clientStorage*`.
- `ApplicationBuilder.i18n / .services / .templateLibraries` fluent setters; `publisher.url` → `website`.
- Channel helpers wrap type-specific fields in `params:`; `channelAction` emits canonical `{type: "channel", action: "channel.<sub>"}`; new `websocketChannel`.
- New code generators: `CCodeGenerator` (single-include `.h` returning escaped JSON `const char*`), `CppCodeGenerator` (single-include `.hpp` with C++11 raw-string `inline std::string` + namespace option).
- Bumps `flutter_mcp_ui_core` to `^0.4.0`.

## [0.3.0] - 2026-04-28 - MCP UI DSL 1.3 (Material 3 Helpers)

### Changed (breaking)
- **`themeDefinition(...)`** new helper produces a strongly-typed `core.ThemeDefinition` covering all 14 token domains. Replaces legacy `themeConfig(...)` 5-section helper.
- **`themeColors(...)`** rewritten for M3 28-role + 6 semantic + `seed` + `stateLayer`. Seed-only calls let the runtime derive the rest via HCT.
- **`themeTypography(...)`** rewritten for M3 15-role with canonical type-scale defaults.
- **`themeSpacing(...)`** rewritten for the 9-step 8pt grid plus optional layout aliases. Larger-step keys now follow `2xl / 3xl / 4xl`.
- **`themeElevation(...)`** rewritten for M3 6-level with `{shadow, tint}` records.
- Binding helpers now resolve to the new theme paths (`theme.color.<slot>`, `theme.shape.<family>`, `theme.elevation.<level>.shadow`).
- License changed from Apache-2.0 to MIT.

### Added
- **`themeShape(...)`** — new M3 7-family helper.
- New dependency: `mcp_bundle ^0.3.0`.

### Removed
- `themeBorderRadiusValue` binding helper.

## 0.2.4

* Bug fixes

## 0.2.3

* Bug fixes

## 0.2.2

## 0.2.1

### Bug Fixes
- Fixed app generator to use pub.dev packages instead of git URLs
- Added configurable runtime version support

## 0.2.0

### Refactoring
- Major internal refactoring for improved maintainability
- Enhanced code organization and structure
- Improved type safety and validation
- Better separation of concerns

## 0.1.0

### Initial Release

- JSON generation toolkit for creating UI definitions
- Widget templates for all 77+ supported widgets
- Fluent Builder API for programmatic UI construction
- Pre-built UI patterns (forms, dashboards, lists)
- Complete theme system with light/dark mode support
- Theme binding expressions
- Application configuration generator
- Type-safe widget property generation
- Support for all widget categories
- JSON export with formatting
- Based on MCP UI DSL v1.0 specification