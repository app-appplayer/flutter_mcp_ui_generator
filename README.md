# flutter_mcp_ui_generator

JSON generation toolkit for the Flutter MCP UI runtime. Programmatically create UI definitions with templates, helpers, and a fluent API. Implements the **MCP UI DSL 1.5** specification.

## Features

- **Widget builders** — one static builder per spec widget: **158**, generated from the widget registry so a gap between spec and generator is a build error rather than silent drift.
- **Identity actions** — `identityPromoteAction` / `identityReleaseAction` (spec §8.9.3), and `origin(connectionId)` for naming the origin that serves a definition (§1.9).
- **Material 3 theme helpers** — `themeDefinition`, `themeColors` (28-role + 6 semantic + seed + state layer), `themeTypography` (15-role), `themeSpacing` (9-step 8pt grid + layout aliases), `themeShape` (7-family), `themeElevation` (6-level with shadow + tint).
- **Binding helpers** — `themeColor`, `themeShapeValue`, `themeElevationValue`, plus state and bundle binding helpers.
- **Pre-built patterns** — forms, dashboards, lists.
- **Light/dark mode** support out of the box.
- **Confirmation** — `withConfirmation(action, message:)` marks a client action to be confirmed by the host before it is performed (spec 04 §4.12).

## DSL 1.5

What this package generated for 1.4 is valid 1.5, and a definition may
declare `version: '1.5'`. 1.5 defines who performs what a document asks for —
the runtime draws, the host performs.

### What changed from 1.4

| Subject | 1.4 | 1.5 |
|---------|-----|-----|
| A client action the host cannot or will not perform | The runtime showed its own dialog or error | Fails through `onError` with a code; nothing is shown |
| Confirmation (`confirmMessage`, `requireConfirmation`) | A dialog of the runtime, English buttons | The host's window; declined is `CANCELED` |
| Labels and words the document left out | Filled in by the runtime (`Item 1`, `Submit`) | Not filled in; default words come from the host |
| `errorBoundary` with no `fallback` | A stock error card | Nothing |
| MCP resources a page shows | `resourceAction` in a lifecycle hook, bound into state | Declared: `PageBuilder.resources` / `ApplicationBuilder.resources` with `declaredResource`, read as `{{resources.<name>.value}}`; `refreshResource` reads one again |
| When a permission is asked for | Not expressible in a document | `requestTiming` on a declared category (`upfront`, `justInTime`, `contextual`) |
| Generated JSON | `clientClipboardAction` and `clientSaveFile` wrote fields no runtime read | They write the fields of the specification (`params.action`, `params.content`, `fileName`); `withConfirmation` is new |

That matters to an author in three places:

- **Write an `onError` on client actions.** A host need not supply every
  operation. One it does not supply fails with code `UNSUPPORTED`; the
  runtime shows nothing, so the document decides what the person sees.
- **Confirmation is the host's window.** `confirmMessage` carries your
  sentence; the title and buttons are the host's. Declined is `CANCELED`; a
  host with no confirmation is `UNSUPPORTED`. For a confirmation in your own
  design, define a `dialog` and fire the action from it.
- **Label what you want labelled.** The runtime invents no text. A tab, a
  step or a series you leave unlabelled has no label, and words such as a
  submit button's default come from the host.

```dart
final save = MCPUIJsonGenerator.withConfirmation(
  MCPUIJsonGenerator.clientWriteFile(
    path: '{{file.path}}',
    content: '{{file.text}}',
    onError: MCPUIJsonGenerator.stateAction(
      action: 'set', binding: 'error', value: '{{event.code}}'),
  ),
  message: 'Save changes?',
);
```

## Quick Start

```dart
import 'package:flutter_mcp_ui_generator/flutter_mcp_ui_generator.dart';

final home = MCPUIJsonGenerator.page(
  title: 'Home',
  content: MCPUIJsonGenerator.linear(
    direction: 'vertical',
    children: [
      MCPUIJsonGenerator.text('Hello'),
      MCPUIJsonGenerator.button(
        label: 'Click',
        click: MCPUIJsonGenerator.toolAction('greet'),
      ),
    ],
  ),
);

final app = MCPUIJsonGenerator.application(
  title: 'My App',
  version: '1.5',
  routes: {'/': 'ui://pages/home'},
  theme: MCPUIJsonGenerator.themeDefinition(
    color: MCPUIJsonGenerator.themeColors(seed: '#3F51B5'),
    typography: MCPUIJsonGenerator.themeTypography(),
    spacing: MCPUIJsonGenerator.themeSpacing(),
  ).toJson(),
);
```

## Learn more

- **Samples** — runnable examples: [github.com/makemind-academy](https://github.com/makemind-academy)
- **Lessons** — step-by-step courses: [academy.makemind.dev](https://academy.makemind.dev)
- **Magazine** — articles and case studies: [makemind.dev](https://makemind.dev)

## Support

- [Issue Tracker](https://github.com/app-appplayer/flutter_mcp_ui_generator/issues)
- [Discussions](https://github.com/app-appplayer/flutter_mcp_ui_generator/discussions)

## License

MIT — see [LICENSE](LICENSE).
