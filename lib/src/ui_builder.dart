import 'json_generator.dart';

/// Fluent API for building MCP UI definitions
///
/// Provides a chainable interface for constructing UI definitions
/// Compatible with MCP UI DSL v1.0 specification
class MCPUIBuilder {
  final Map<String, dynamic> _definition = {};

  MCPUIBuilder();

  // ===== Application Builder =====

  /// Start building an application
  static ApplicationBuilder application({
    required String title,
    required String version,
  }) {
    return ApplicationBuilder(title: title, version: version);
  }

  /// Start building a page
  static PageBuilder page({
    required String title,
  }) {
    return PageBuilder(title: title);
  }

  // ===== Widget Builders =====

  /// Start with a linear layout (MCP UI DSL v1.0)
  static LinearBuilder linear() => LinearBuilder();

  /// Start with a box (MCP UI DSL v1.0)
  static BoxBuilder box() => BoxBuilder();

  /// Start with a stack
  static StackBuilder stack() => StackBuilder();

  /// Start with a center
  static CenterBuilder center() => CenterBuilder();

  /// Start with a card
  static CardBuilder card() => CardBuilder();

  /// Start with a list view
  static ListViewBuilder listView({
    required String items,
    required Map<String, dynamic> itemTemplate,
  }) {
    return ListViewBuilder(items: items, itemTemplate: itemTemplate);
  }

  /// Start with a grid view
  static GridViewBuilder gridView({
    required String items,
    required Map<String, dynamic> itemTemplate,
  }) {
    return GridViewBuilder(items: items, itemTemplate: itemTemplate);
  }

  /// Build the final definition
  Map<String, dynamic> build() => _definition;
}

// ===== Application Builder =====

class ApplicationBuilder {
  final Map<String, dynamic> _definition;
  final Map<String, String> _routes = {};

  /// [version] is the DSL version the definition targets (spec §1.7), e.g.
  /// `MCPUIDSLVersion.current` — not the application's release number.
  ApplicationBuilder({
    required String title,
    required String version,
  }) : _definition = {
          'type': 'application',
          'title': title,
          'version': version,
          'routes': {},
        } {
    _definition['routes'] = _routes;
  }

  ApplicationBuilder initialRoute(String route) {
    _definition['initialRoute'] = route;
    return this;
  }

  ApplicationBuilder addRoute(String path, String resourceUri) {
    _routes[path] = resourceUri;
    return this;
  }

  ApplicationBuilder theme(Map<String, dynamic> theme) {
    _definition['theme'] = theme;
    return this;
  }

  /// Add a complete theme with all sections
  ApplicationBuilder fullTheme({
    String mode = 'light',
    Map<String, dynamic>? colors,
    Map<String, dynamic>? typography,
    Map<String, dynamic>? spacing,
    Map<String, dynamic>? borderRadius,
    Map<String, dynamic>? elevation,
    Map<String, dynamic>? light,
    Map<String, dynamic>? dark,
  }) {
    _definition['theme'] = {
      'mode': mode,
      if (colors != null) 'colors': colors,
      if (typography != null) 'typography': typography,
      if (spacing != null) 'spacing': spacing,
      if (borderRadius != null) 'borderRadius': borderRadius,
      if (elevation != null) 'elevation': elevation,
      if (light != null) 'light': light,
      if (dark != null) 'dark': dark,
    };
    return this;
  }

  /// Set theme mode
  ApplicationBuilder themeMode(String mode) {
    if (_definition['theme'] == null) {
      _definition['theme'] = {};
    }
    _definition['theme']['mode'] = mode;
    return this;
  }

  /// Add theme colors
  ApplicationBuilder themeColors(Map<String, dynamic> colors) {
    if (_definition['theme'] == null) {
      _definition['theme'] = {};
    }
    _definition['theme']['colors'] = colors;
    return this;
  }

  /// Add theme typography
  ApplicationBuilder themeTypography(Map<String, dynamic> typography) {
    if (_definition['theme'] == null) {
      _definition['theme'] = {};
    }
    _definition['theme']['typography'] = typography;
    return this;
  }

  /// Add theme spacing
  ApplicationBuilder themeSpacing(Map<String, dynamic> spacing) {
    if (_definition['theme'] == null) {
      _definition['theme'] = {};
    }
    _definition['theme']['spacing'] = spacing;
    return this;
  }

  ApplicationBuilder navigation(Map<String, dynamic> navigation) {
    _definition['navigation'] = navigation;
    return this;
  }

  ApplicationBuilder initialState(Map<String, dynamic> state) {
    _definition['state'] = {'initial': state};
    return this;
  }

  // ===== v1.2 Metadata Methods =====

  /// Set app unique identifier (e.g., `com.example.myapp`)
  ApplicationBuilder id(String id) {
    _definition['id'] = id;
    return this;
  }

  /// Set app description for listing display
  ApplicationBuilder description(String description) {
    _definition['description'] = description;
    return this;
  }

  /// Set app icon — URL, data URI, or `bundle://` reference
  ApplicationBuilder icon(String icon) {
    _definition['icon'] = icon;
    return this;
  }

  /// Set splash screen configuration
  ///
  /// [image] — splash image URL, data URI, or `bundle://` reference
  /// [backgroundColor] — background hex color (e.g., `#FFFFFF`)
  /// [duration] — display duration in milliseconds
  ApplicationBuilder splash({
    String? image,
    String? backgroundColor,
    int? duration,
  }) {
    _definition['splash'] = {
      if (image != null) 'image': image,
      if (backgroundColor != null) 'backgroundColor': backgroundColor,
      if (duration != null) 'duration': duration,
    };
    return this;
  }

  /// Set app category (e.g., `productivity`, `education`, `entertainment`)
  ApplicationBuilder category(String category) {
    _definition['category'] = category;
    return this;
  }

  /// Set publisher information
  ///
  /// [name] — publisher display name (required)
  /// [logo] — publisher logo URL or data URI
  /// [website] — publisher website URL (spec § PublisherInfo `website`)
  /// [email] — contact email
  ApplicationBuilder publisher({
    required String name,
    String? logo,
    String? website,
    String? email,
  }) {
    _definition['publisher'] = {
      'name': name,
      if (logo != null) 'logo': logo,
      if (website != null) 'website': website,
      if (email != null) 'email': email,
    };
    return this;
  }

  /// Set creation and update timestamps (ISO 8601 strings)
  ApplicationBuilder timestamps({
    String? createdAt,
    String? updatedAt,
  }) {
    _definition['timestamps'] = {
      if (createdAt != null) 'createdAt': createdAt,
      if (updatedAt != null) 'updatedAt': updatedAt,
    };
    return this;
  }

  /// Set preview screenshots — URLs, data URIs, or `bundle://` references
  ApplicationBuilder screenshots(List<String> screenshots) {
    _definition['screenshots'] = screenshots;
    return this;
  }

  // ===== v1.3 Dashboard =====

  /// Set dashboard compact rendering configuration (v1.3)
  ///
  /// [content] — compact widget tree for dashboard display
  /// [refreshInterval] — auto-refresh interval in milliseconds
  /// [onTap] — action when dashboard card is tapped
  ApplicationBuilder dashboard({
    required Map<String, dynamic> content,
    int? refreshInterval,
    Map<String, dynamic>? onTap,
  }) {
    _definition['dashboard'] = {
      'content': content,
      if (refreshInterval != null) 'refreshInterval': refreshInterval,
      if (onTap != null) 'onTap': onTap,
    };
    return this;
  }

  /// Set application-scope `i18n` block per spec § 12.1.1.
  ApplicationBuilder i18n({
    required String defaultLocale,
    List<String>? locales,
    String? fallbackLocale,
    Map<String, dynamic>? text,
    Map<String, dynamic>? pluralization,
    Map<String, dynamic>? numberFormat,
    Map<String, dynamic>? dateFormat,
    Map<String, dynamic>? textDirection,
  }) {
    _definition['i18n'] = {
      'defaultLocale': defaultLocale,
      if (locales != null) 'locales': locales,
      if (fallbackLocale != null) 'fallbackLocale': fallbackLocale,
      if (text != null) 'text': text,
      if (pluralization != null) 'pluralization': pluralization,
      if (numberFormat != null) 'numberFormat': numberFormat,
      if (dateFormat != null) 'dateFormat': dateFormat,
      if (textDirection != null) 'textDirection': textDirection,
    };
    return this;
  }

  /// Register an application-scope background service (spec § 1.2.1).
  ApplicationBuilder services(Map<String, Map<String, dynamic>> services) {
    _definition['services'] = services;
    return this;
  }

  /// Declare the MCP resources read for as long as the application runs
  /// (v1.5, 03 §3.5.6), by name; each is a
  /// [MCPUIJsonGenerator.declaredResource]. Every page reads them.
  ApplicationBuilder resources(Map<String, Map<String, dynamic>> declared) {
    _definition['resources'] = declared;
    return this;
  }

  /// Set the application-lifetime hooks (01 §1.5): `onInit`, `onReady`,
  /// `onMount`, `onPause`, `onResume`, `onUnmount`, `onDestroy`, each an
  /// action or a list of actions.
  ApplicationBuilder lifecycle(Map<String, dynamic> hooks) {
    _definition['lifecycle'] = hooks;
    return this;
  }

  /// Define the application's templates by name (09 §9.2).
  ApplicationBuilder templates(Map<String, Map<String, dynamic>> templates) {
    _definition['templates'] = templates;
    return this;
  }

  /// Declare the permissions the application asks for (07).
  ApplicationBuilder permissions(Map<String, dynamic> permissions) {
    _definition['permissions'] = permissions['permissions'] ?? permissions;
    return this;
  }

  /// Declare the channels open for as long as the application runs.
  ApplicationBuilder channels(Map<String, dynamic> channelDefs) {
    _definition['channels'] = channelDefs['channels'] ?? channelDefs;
    return this;
  }

  /// Set how actions taken without a network are held and sent (15 §15.2.3):
  /// the queue's [maxSize] (0: no limit), what [overflow] does to an action
  /// past it (`dropOldest`, `rejectNewest`, `error`), the dispatch
  /// [strategy] (`sequential`, `parallel`, `smart`) and what [onConflict]
  /// does (`clientWins`, `serverWins`, `lastWriteWins`, `merge`, `manual`).
  ApplicationBuilder sync({
    int? maxSize,
    String? overflow,
    String? strategy,
    String? onConflict,
  }) {
    final queue = <String, dynamic>{
      if (maxSize != null) 'maxSize': maxSize,
      if (overflow != null) 'overflow': overflow,
      if (strategy != null) 'strategy': strategy,
    };
    _definition['sync'] = <String, dynamic>{
      if (queue.isNotEmpty) 'queue': queue,
      if (onConflict != null) 'onConflict': onConflict,
    };
    return this;
  }

  /// Pin the form factor class responsive values and widgets use
  /// (14 §14.1.3): `auto`, `compact`, `medium`, `expanded`, `large`,
  /// `extraLarge` or `embedded`.
  ApplicationBuilder responsive({required String formFactor}) {
    _definition['responsive'] = <String, dynamic>{'formFactor': formFactor};
    return this;
  }

  /// Set the widths, in logical pixels, at which each form factor class
  /// begins (14 §14.1.2), by class name.
  ApplicationBuilder breakpoints(Map<String, num> boundaries) {
    _definition['breakpoints'] = boundaries;
    return this;
  }

  /// Reference remote template libraries per spec § 9.11.1.
  /// Each entry is a `{ uri, version?, integrity? }` map.
  ApplicationBuilder templateLibraries(
      List<Map<String, dynamic>> libraries) {
    _definition['templateLibraries'] = libraries;
    return this;
  }

  Map<String, dynamic> build() => _definition;
}

// ===== Page Builder =====

class PageBuilder {
  final Map<String, dynamic> _definition;

  PageBuilder({required String title})
      : _definition = {
          'type': 'page',
          'title': title,
        };

  PageBuilder content(Map<String, dynamic> content) {
    _definition['content'] = content;
    return this;
  }

  PageBuilder route(String route) {
    _definition['route'] = route;
    return this;
  }

  PageBuilder initialState(Map<String, dynamic> state) {
    _definition['state'] = {'initial': state};
    return this;
  }

  PageBuilder onInit(List<Map<String, dynamic>> actions) {
    _definition['lifecycle'] ??= <String, dynamic>{};
    (_definition['lifecycle'] as Map<String, dynamic>)['onInit'] = actions;
    return this;
  }

  PageBuilder onDestroy(List<Map<String, dynamic>> actions) {
    _definition['lifecycle'] ??= <String, dynamic>{};
    (_definition['lifecycle'] as Map<String, dynamic>)['onDestroy'] = actions;
    return this;
  }

  /// Set the page-lifetime hooks (01 §1.5): `onInit`, `onReady`, `onMount`,
  /// `onPause`, `onResume`, `onUnmount`, `onDestroy`, each an action or a
  /// list of actions. Hooks set earlier by name are kept unless named here.
  PageBuilder lifecycle(Map<String, dynamic> hooks) {
    _definition['lifecycle'] = <String, dynamic>{
      ...?(_definition['lifecycle'] as Map<String, dynamic>?),
      ...hooks,
    };
    return this;
  }

  /// Replace theme values for this page (05).
  PageBuilder themeOverride(Map<String, dynamic> theme) {
    _definition['themeOverride'] = theme;
    return this;
  }

  /// Pin the form factor class this page uses (14 §14.1.3): `auto`,
  /// `compact`, `medium`, `expanded`, `large`, `extraLarge` or `embedded`.
  PageBuilder responsive({required String formFactor}) {
    _definition['responsive'] = <String, dynamic>{'formFactor': formFactor};
    return this;
  }

  /// Set the page's validation block.
  PageBuilder validation(Map<String, dynamic> validation) {
    _definition['validation'] = validation;
    return this;
  }

  /// Set the handlers of named events (14 §14.8).
  PageBuilder on(Map<String, dynamic> handlers) {
    _definition['on'] = handlers;
    return this;
  }

  /// Set what runs when the orientation changes (14 §14.4.1): an action or
  /// a list of actions.
  PageBuilder onOrientationChange(Object actions) {
    _definition['onOrientationChange'] = actions;
    return this;
  }

  /// Ask the host to hold an orientation (14 §14.4.2): `portrait`,
  /// `landscape` or `any`.
  PageBuilder lockOrientation(String orientation) {
    _definition['lockOrientation'] = orientation;
    return this;
  }

  /// Set the DSL version the page targets (spec §1.7), e.g. `1.5`.
  PageBuilder version(String version) {
    _definition['version'] = version;
    return this;
  }

  /// Declare required permissions (v1.1)
  PageBuilder permissions(Map<String, dynamic> permissions) {
    _definition['permissions'] = permissions['permissions'] ?? permissions;
    return this;
  }

  /// Declare bidirectional channels (v1.1)
  PageBuilder channels(Map<String, dynamic> channelDefs) {
    _definition['channels'] = channelDefs['channels'] ?? channelDefs;
    return this;
  }

  /// Declare the MCP resources the page shows (v1.5, 03 §3.5.6), by name;
  /// each is a [MCPUIJsonGenerator.declaredResource].
  PageBuilder resources(Map<String, Map<String, dynamic>> declared) {
    _definition['resources'] = declared;
    return this;
  }

  Map<String, dynamic> build() => _definition;
}

// ===== Layout Widget Builders =====

/// Builder for box widgets (MCP UI DSL v1.0)
class BoxBuilder {
  final Map<String, dynamic> _definition = {'type': 'box'};

  BoxBuilder child(Map<String, dynamic> child) {
    _definition['child'] = child;
    return this;
  }

  BoxBuilder width(double width) {
    _definition['width'] = width;
    return this;
  }

  BoxBuilder height(double height) {
    _definition['height'] = height;
    return this;
  }

  BoxBuilder color(String color) {
    _definition['color'] = color;
    return this;
  }

  BoxBuilder padding(Map<String, dynamic> padding) {
    _definition['padding'] = padding;
    return this;
  }

  BoxBuilder margin(Map<String, dynamic> margin) {
    _definition['margin'] = margin;
    return this;
  }

  BoxBuilder decoration(Map<String, dynamic> decoration) {
    _definition['decoration'] = decoration;
    return this;
  }

  Map<String, dynamic> build() => _definition;
}

class StackBuilder {
  final Map<String, dynamic> _definition = {
    'type': 'stack',
    'children': [],
  };

  StackBuilder add(Map<String, dynamic> child) {
    (_definition['children'] as List).add(child);
    return this;
  }

  StackBuilder addAll(List<Map<String, dynamic>> children) {
    (_definition['children'] as List).addAll(children);
    return this;
  }

  StackBuilder alignment(String alignment) {
    _definition['alignment'] = alignment;
    return this;
  }

  StackBuilder fit(String fit) {
    _definition['fit'] = fit;
    return this;
  }

  Map<String, dynamic> build() => _definition;
}

class CenterBuilder {
  final Map<String, dynamic> _definition = {'type': 'center'};

  CenterBuilder child(Map<String, dynamic> child) {
    _definition['child'] = child;
    return this;
  }

  Map<String, dynamic> build() => _definition;
}

class CardBuilder {
  final Map<String, dynamic> _definition = {'type': 'card'};

  CardBuilder child(Map<String, dynamic> child) {
    _definition['child'] = child;
    return this;
  }

  CardBuilder elevation(double elevation) {
    _definition['elevation'] = elevation;
    return this;
  }

  CardBuilder margin(Map<String, dynamic> margin) {
    _definition['margin'] = margin;
    return this;
  }

  CardBuilder shape(Map<String, dynamic> shape) {
    _definition['shape'] = shape;
    return this;
  }

  Map<String, dynamic> build() => _definition;
}

// ===== List Widget Builders =====

class ListViewBuilder {
  final Map<String, dynamic> _definition;

  ListViewBuilder({
    required String items,
    required Map<String, dynamic> itemTemplate,
  }) : _definition = {
          'type': 'list',
          'items': items,
          'itemTemplate': itemTemplate,
        };

  ListViewBuilder spacing(double spacing) {
    _definition['spacing'] = spacing;
    return this;
  }

  ListViewBuilder shrinkWrap(bool shrinkWrap) {
    _definition['shrinkWrap'] = shrinkWrap;
    return this;
  }

  ListViewBuilder orientation(String direction) {
    _definition['orientation'] = direction;
    return this;
  }

  Map<String, dynamic> build() => _definition;
}

class GridViewBuilder {
  final Map<String, dynamic> _definition;

  GridViewBuilder({
    required String items,
    required Map<String, dynamic> itemTemplate,
  }) : _definition = {
          'type': 'grid',
          'items': items,
          'itemTemplate': itemTemplate,
        };

  GridViewBuilder crossAxisCount(int count) {
    _definition['crossAxisCount'] = count;
    return this;
  }

  GridViewBuilder mainAxisSpacing(double spacing) {
    _definition['mainAxisSpacing'] = spacing;
    return this;
  }

  GridViewBuilder crossAxisSpacing(double spacing) {
    _definition['crossAxisSpacing'] = spacing;
    return this;
  }

  GridViewBuilder childAspectRatio(double ratio) {
    _definition['childAspectRatio'] = ratio;
    return this;
  }

  Map<String, dynamic> build() => _definition;
}

// ===== Quick Builders =====

/// Quick builder functions for common patterns
class QuickBuilders {
  /// Create a simple text button
  static Map<String, dynamic> textButton(
      String label, Map<String, dynamic> click) {
    return MCPUIJsonGenerator.button(
      label: label,
      click: click,
      variant: 'text',
    );
  }

  /// Create an elevated button with icon
  static Map<String, dynamic> iconButton({
    required String label,
    required String icon,
    required Map<String, dynamic> click,
  }) {
    return MCPUIJsonGenerator.button(
      label: label,
      icon: icon,
      click: click,
      variant: 'elevated',
    );
  }

  /// Create a simple form field
  static Map<String, dynamic> formField({
    required String label,
    required String path,
    String? placeholder,
    String? helperText,
  }) {
    return MCPUIJsonGenerator.textInput(
      label: label,
      value: MCPUIJsonGenerator.binding(path),
      change: MCPUIJsonGenerator.stateAction(
        action: 'set',
        binding: path,
        value: '{{event.value}}',
      ),
      placeholder: placeholder,
      helperText: helperText,
    );
  }

  /// Create a labeled section
  static Map<String, dynamic> section({
    required String title,
    required List<Map<String, dynamic>> children,
  }) {
    return MCPUIJsonGenerator.linear(
      direction: 'vertical',
      children: [
        MCPUIJsonGenerator.text(
          title,
          style: MCPUIJsonGenerator.textStyle(
            fontSize: 18,
            fontWeight: 'bold',
          ),
        ),
        MCPUIJsonGenerator.sizedBox(height: 8),
        ...children,
      ],
    );
  }

  /// Create a loading indicator
  static Map<String, dynamic> loadingIndicator([String? message]) {
    return MCPUIJsonGenerator.center(
      child: MCPUIJsonGenerator.linear(
        direction: 'vertical',
        children: [
          MCPUIJsonGenerator.loadingIndicator(indicatorType: 'circular'),
          if (message != null) ...[
            MCPUIJsonGenerator.sizedBox(height: 16),
            MCPUIJsonGenerator.text(message),
          ],
        ],
      ),
    );
  }

  /// Create an error message
  static Map<String, dynamic> errorMessage(String message) {
    return MCPUIJsonGenerator.box(
      padding: MCPUIJsonGenerator.edgeInsets(all: 16),
      decoration: MCPUIJsonGenerator.decoration(
        color: '#FFffebee',
        borderRadius: 8,
      ),
      child: MCPUIJsonGenerator.linear(
        direction: 'horizontal',
        children: [
          MCPUIJsonGenerator.icon(
            icon: 'error',
            color: '#FFc62828',
          ),
          MCPUIJsonGenerator.sizedBox(width: 8),
          MCPUIJsonGenerator.expanded(
            child: MCPUIJsonGenerator.text(
              message,
              style: MCPUIJsonGenerator.textStyle(color: '#FFc62828'),
            ),
          ),
        ],
      ),
    );
  }
}

/// Builder for linear layout (MCP UI DSL v1.0)
class LinearBuilder {
  final Map<String, dynamic> _definition = {
    'type': 'linear',
    'children': [],
    'direction': 'vertical',
  };

  LinearBuilder add(Map<String, dynamic> child) {
    (_definition['children'] as List).add(child);
    return this;
  }

  LinearBuilder addAll(List<Map<String, dynamic>> children) {
    (_definition['children'] as List).addAll(children);
    return this;
  }

  LinearBuilder direction(String direction) {
    _definition['direction'] = direction;
    return this;
  }

  LinearBuilder distribution(String distribution) {
    _definition['distribution'] = distribution;
    return this;
  }

  LinearBuilder alignment(String alignment) {
    _definition['alignment'] = alignment;
    return this;
  }

  /// Sets the spacing between children. The `gap` parameter maps to the
  /// `spacing` property in the generated JSON output.
  LinearBuilder gap(double gap) {
    _definition['spacing'] = gap;
    return this;
  }

  LinearBuilder wrap(bool wrap) {
    _definition['wrap'] = wrap;
    return this;
  }

  /// Set direction to vertical
  LinearBuilder vertical() {
    _definition['direction'] = 'vertical';
    return this;
  }

  /// Set direction to horizontal
  LinearBuilder horizontal() {
    _definition['direction'] = 'horizontal';
    return this;
  }

  Map<String, dynamic> build() => _definition;
}
