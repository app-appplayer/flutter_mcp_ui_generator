import 'dart:convert';
import 'package:flutter_mcp_ui_core/flutter_mcp_ui_core.dart' as core;

/// MCP UI JSON Generator v1.0
///
/// Generates JSON UI definitions for MCP UI DSL v1.0 specification
/// Compatible with flutter_mcp_ui_runtime
class MCPUIJsonGenerator {
  // ===== MCP UI DSL v1.0 Dimension Helpers =====

  /// Create a dimension value in MCP UI DSL v1.0 format
  /// Format: {"value": 100, "unit": "px"}
  static Map<String, dynamic> dimension(double value, [String unit = 'px']) {
    return {
      'value': value,
      'unit': unit,
    };
  }

  /// Helper to convert direct number to dimension format if needed
  /// Returns either the direct number or the MCP UI DSL v1.0 format
  /// Set useMCPFormat to true to always use MCP UI DSL v1.0 format
  static dynamic toDimension(double? value,
      {bool useMCPFormat = false, String unit = 'px'}) {
    if (value == null) return null;
    return useMCPFormat ? dimension(value, unit) : value;
  }

  // ===== Spec-based Widget Creation =====

  /// Create a widget using the spec registry with validation
  static Map<String, dynamic> createWidget(
      String type, Map<String, dynamic> params) {
    // Validate widget type exists
    if (!core.WidgetTypes.allTypes.contains(type)) {
      throw Exception('Unknown widget type: $type');
    }

    final widget = <String, dynamic>{'type': type};
    widget.addAll(params);
    return widget;
  }

  /// Create a validated action using the action spec registry
  static Map<String, dynamic> createAction({
    required String type,
    Map<String, dynamic>? params,
  }) {
    final action = <String, dynamic>{'type': type};
    if (params != null) {
      action.addAll(params);
    }
    return action;
  }

  // ===== Application & Page Builders =====

  /// Create an application definition.
  ///
  /// [version] is the DSL version the definition targets (spec §1.7), e.g.
  /// `MCPUIDSLVersion.current` — not the application's release number, which
  /// belongs in `ui://app/info` and the bundle manifest.
  static Map<String, dynamic> application({
    required String title,
    required String version,
    required Map<String, String> routes,
    String initialRoute = '/',
    Map<String, dynamic>? theme,
    Map<String, dynamic>? navigation,
    Map<String, dynamic>? state,
    Map<String, dynamic>? dashboard,
  }) {
    return {
      'type': 'application',
      'title': title,
      'version': version,
      'initialRoute': initialRoute,
      'routes': routes,
      if (theme != null) 'theme': theme,
      if (navigation != null) 'navigation': navigation,
      if (state != null) 'state': state,
      if (dashboard != null) 'dashboard': dashboard,
    };
  }

  /// Create a dashboard configuration (v1.3)
  static Map<String, dynamic> dashboard({
    required Map<String, dynamic> content,
    int? refreshInterval,
    Map<String, dynamic>? onTap,
  }) {
    return {
      'content': content,
      if (refreshInterval != null) 'refreshInterval': refreshInterval,
      if (onTap != null) 'onTap': onTap,
    };
  }

  /// Create a page definition
  static Map<String, dynamic> page({
    required String title,
    required Map<String, dynamic> content,
    String? route,
    Map<String, dynamic>? state,
    Map<String, dynamic>? lifecycle,
  }) {
    return {
      'type': 'page',
      'title': title,
      'content': content,
      if (route != null) 'route': route,
      if (state != null) 'state': state,
      if (lifecycle != null) 'lifecycle': lifecycle,
    };
  }

  // ===== Layout Widgets =====

  /// Create a linear layout (MCP UI DSL v1.0)
  /// Supports both vertical and horizontal directions
  static Map<String, dynamic> linear({
    required List<Map<String, dynamic>> children,
    String direction = 'vertical',
    String distribution = 'start',
    String alignment = 'start',
    double? spacing,
    @Deprecated('Use spacing instead') double? gap,
    bool wrap = false,
  }) {
    return {
      'type': 'linear',
      'children': children,
      'direction': direction,
      'distribution': distribution,
      'alignment': alignment,
      if (spacing != null)
        'spacing': spacing
      else if (gap != null)
        'spacing': gap,
      'wrap': wrap,
    };
  }

  /// Create a box widget (MCP UI DSL v1.0 alias for container)
  static Map<String, dynamic> box({
    Map<String, dynamic>? child,
    double? width,
    double? height,
    Map<String, dynamic>? padding,
    Map<String, dynamic>? margin,
    Map<String, dynamic>? decoration,
    String? color,
  }) {
    return {
      'type': 'box',
      if (child != null) 'child': child,
      if (width != null) 'width': width,
      if (height != null) 'height': height,
      if (padding != null) 'padding': padding,
      if (margin != null) 'margin': margin,
      if (decoration != null) 'decoration': decoration,
      if (color != null) 'color': color,
    };
  }

  static Map<String, dynamic> stack({
    required List<Map<String, dynamic>> children,
    String alignment = 'topLeft',
    String fit = 'loose',
  }) {
    return {
      'type': 'stack',
      'children': children,
      'alignment': alignment,
      'fit': fit,
    };
  }

  static Map<String, dynamic> center({
    required Map<String, dynamic> child,
  }) {
    return {
      'type': 'center',
      'child': child,
    };
  }

  static Map<String, dynamic> expanded({
    required Map<String, dynamic> child,
    int? flex,
  }) {
    return {
      'type': 'expanded',
      'child': child,
      if (flex != null) 'flex': flex,
    };
  }

  static Map<String, dynamic> padding({
    required Map<String, dynamic> child,
    required Map<String, dynamic> padding,
  }) {
    return {
      'type': 'padding',
      'child': child,
      'padding': padding,
    };
  }

  static Map<String, dynamic> sizedBox({
    Map<String, dynamic>? child,
    double? width,
    double? height,
  }) {
    return {
      'type': 'sizedBox',
      if (child != null) 'child': child,
      if (width != null) 'width': width,
      if (height != null) 'height': height,
    };
  }

  static Map<String, dynamic> conditionalWidget({
    required String condition,
    required Map<String, dynamic> then,
    Map<String, dynamic>? orElse,
  }) {
    return {
      'type': 'conditional',
      'condition': condition,
      'then': then,
      if (orElse != null) 'else': orElse,
    };
  }

  /// Create a mediaQuery conditional renderer (MCP UI DSL v1.1)
  ///
  /// Renders different widget subtrees based on media query conditions.
  /// Condition examples: "minWidth: 600", "orientation: landscape", "platform: desktop"
  static Map<String, dynamic> mediaQuery({
    required String condition,
    required Map<String, dynamic> then,
    Map<String, dynamic>? orElse,
  }) {
    return {
      'type': 'mediaQuery',
      'condition': condition,
      'then': then,
      if (orElse != null) 'else': orElse,
    };
  }

  /// Create a scroll-view widget (MCP UI DSL v1.0)
  static Map<String, dynamic> scrollView({
    required Map<String, dynamic> child,
    String scrollDirection = 'vertical',
    bool reverse = false,
    Map<String, dynamic>? padding,
    bool primary = true,
    String? physics,
  }) {
    return {
      'type': 'scrollView',
      'child': child,
      'scrollDirection': scrollDirection,
      'reverse': reverse,
      if (padding != null) 'padding': padding,
      'primary': primary,
      if (physics != null) 'physics': physics,
    };
  }

  /// Create a flexible widget
  static Map<String, dynamic> flexible({
    required Map<String, dynamic> child,
    int flex = 1,
    String fit = 'loose',
  }) {
    return {
      'type': 'flexible',
      'child': child,
      'flex': flex,
      'fit': fit,
    };
  }

  // ===== Display Widgets =====

  /// A `text` widget. The string goes in `text`, the canonical field
  /// (spec §2.5.1); `content` is its legacy alias (§17.3).
  static Map<String, dynamic> text(
    String content, {
    Map<String, dynamic>? style,
    String? textAlign,
    int? maxLines,
    String? overflow,
    String? testId,
  }) {
    return {
      'type': 'text',
      'text': content,
      if (style != null) 'style': style,
      if (textAlign != null) 'textAlign': textAlign,
      if (maxLines != null) 'maxLines': maxLines,
      if (overflow != null) 'overflow': overflow,
      if (testId != null) 'testId': testId,
    };
  }

  static Map<String, dynamic> image({
    required String src,
    double? width,
    double? height,
    String fit = 'contain',
    String? testId,
  }) {
    return {
      'type': 'image',
      'src': src,
      if (width != null) 'width': width,
      if (height != null) 'height': height,
      'fit': fit,
      if (testId != null) 'testId': testId,
    };
  }

  static Map<String, dynamic> icon({
    required String icon,
    double size = 24,
    String? color,
  }) {
    return {
      'type': 'icon',
      'icon': icon,
      'size': size,
      if (color != null) 'color': color,
    };
  }

  static Map<String, dynamic> card({
    required Map<String, dynamic> child,
    double elevation = 2,
    Map<String, dynamic>? margin,
    Map<String, dynamic>? shape,
  }) {
    return {
      'type': 'card',
      'child': child,
      'elevation': elevation,
      if (margin != null) 'margin': margin,
      if (shape != null) 'shape': shape,
    };
  }

  static Map<String, dynamic> divider({
    double thickness = 1,
    String? color,
    double? indent,
    double? endIndent,
  }) {
    return {
      'type': 'divider',
      'thickness': thickness,
      if (color != null) 'color': color,
      if (indent != null) 'indent': indent,
      if (endIndent != null) 'endIndent': endIndent,
    };
  }

  /// Create a progressBar (canonical per spec 17_Naming §17.2.1).
  static Map<String, dynamic> progressBar({
    double? value,
    String? color,
    double size = 24,
    String indicatorType = 'circular',
    String? message,
  }) {
    return {
      'type': 'progressBar',
      if (value != null) 'value': value,
      if (color != null) 'color': color,
      'size': size,
      'indicatorType': indicatorType,
      if (message != null) 'message': message,
    };
  }

  /// Alias for progressBar (legacy name per spec §17.3.1). Emits the canonical
  /// `'type': 'progressBar'` to comply with §17.5.2 canonical emission.
  static Map<String, dynamic> loadingIndicator({
    double? value,
    String? color,
    double size = 24,
    String indicatorType = 'circular',
    String? message,
  }) {
    return progressBar(
      value: value,
      color: color,
      size: size,
      indicatorType: indicatorType,
      message: message,
    );
  }

  // ===== Input Widgets =====

  static Map<String, dynamic> button({
    required String label,
    required Map<String, dynamic> click, // MCP UI DSL callback
    Map<String, dynamic>? doubleClick,
    Map<String, dynamic>? longPress,
    Map<String, dynamic>? rightClick,
    Map<String, dynamic>? hover,
    Map<String, dynamic>? focus,
    Map<String, dynamic>? blur,
    String variant = 'elevated',
    String? icon,
    bool disabled = false,
    bool loading = false,
    String? loadingText,
    String? testId,
  }) {
    return {
      'type': 'button',
      'label': label,
      'onTap': click,
      if (doubleClick != null) 'onDoubleTap': doubleClick,
      if (longPress != null) 'onLongPress': longPress,
      if (rightClick != null) 'onRightClick': rightClick,
      if (hover != null) 'onHover': hover,
      if (focus != null) 'onFocus': focus,
      if (blur != null) 'onBlur': blur,
      'variant': variant,
      if (icon != null) 'icon': icon,
      'disabled': disabled,
      'loading': loading,
      if (loadingText != null) 'loadingText': loadingText,
      if (testId != null) 'testId': testId,
    };
  }

  /// Create a text-input widget (MCP UI DSL v1.0)
  /// Canonical text input widget per spec §2.6.3.
  ///
  /// Either [value]+[change] OR [binding] MUST be provided. [binding] declares
  /// a two-way state path; [value]+[change] gives explicit control. When both
  /// are present, [value]/[change] take precedence (spec §2.6.3).
  ///
  /// [validation] accepts both shapes defined in spec §7.2.1:
  /// * `Map<String, dynamic>` — constraint object `{kind, sanitize, maxLength, pattern, message}`
  /// * `List<Map<String, dynamic>>` — rule array `[{rule, value, message}, ...]`
  static Map<String, dynamic> textInput({
    String? label,
    String? value,
    Map<String, dynamic>? change,
    String? binding,
    Map<String, dynamic>? submit,
    Map<String, dynamic>? focus,
    Map<String, dynamic>? blur,
    String? placeholder,
    String? helperText,
    String? errorText,
    bool obscureText = false,
    int? maxLines,
    String? inputType,
    Object? validation,
    bool? error,
    String? testId,
  }) {
    assert(
      (value != null && change != null) || binding != null,
      'textInput requires either (value + change) or binding (spec §2.6.3).',
    );
    assert(
      validation == null ||
          validation is Map<String, dynamic> ||
          validation is List,
      'textInput validation must be a Map (Shape A) or List (Shape B) per spec §7.2.1.',
    );
    return {
      'type': 'textInput',
      if (label != null) 'label': label,
      if (value != null) 'value': value,
      if (change != null) 'onChange': change,
      if (binding != null) 'binding': binding,
      if (submit != null) 'onSubmit': submit,
      if (focus != null) 'onFocus': focus,
      if (blur != null) 'onBlur': blur,
      if (placeholder != null) 'placeholder': placeholder,
      if (helperText != null) 'helperText': helperText,
      if (errorText != null) 'errorText': errorText,
      'obscureText': obscureText,
      if (maxLines != null) 'maxLines': maxLines,
      if (inputType != null) 'inputType': inputType,
      if (validation != null) 'validation': validation,
      if (error != null) 'error': error,
      if (testId != null) 'testId': testId,
    };
  }

  /// Legacy alias — emits canonical `textInput` per spec §17.3.1, §17.5.2.
  ///
  /// Deprecated in favor of [textInput]. Form-aware behavior is folded into
  /// `textInput` via [binding] and [validation].
  @Deprecated(
      'Use textInput(); textFormField is a legacy alias per spec §17.3.1.')
  static Map<String, dynamic> textFormField({
    String? label,
    String? binding,
    String? value,
    Map<String, dynamic>? change,
    String? placeholder,
    String? helperText,
    String? errorText,
    bool obscureText = false,
    int? maxLines,
    String? inputType,
    Object? validation,
    String? testId,
  }) {
    return textInput(
      label: label,
      binding: binding,
      value: value,
      change: change,
      placeholder: placeholder,
      helperText: helperText,
      errorText: errorText,
      obscureText: obscureText,
      maxLines: maxLines,
      inputType: inputType,
      validation: validation,
      testId: testId,
    );
  }

  static Map<String, dynamic> checkbox({
    required String value,
    required Map<String, dynamic> change, // MCP UI DSL callback
    String? label,
  }) {
    return {
      'type': 'checkbox',
      'value': value,
      'onChange': change,
      if (label != null) 'label': label,
    };
  }

  /// Create a toggle widget (MCP UI DSL v1.0)
  static Map<String, dynamic> toggle({
    required String value,
    required Map<String, dynamic> change, // MCP UI DSL callback
    String? label,
  }) {
    return {
      'type': 'toggle',
      'value': value,
      'onChange': change,
      if (label != null) 'label': label,
    };
  }

  static Map<String, dynamic> slider({
    required String value,
    required Map<String, dynamic> change, // MCP UI DSL callback
    double min = 0,
    double max = 100,
    int? divisions,
    String? label,
  }) {
    return {
      'type': 'slider',
      'value': value,
      'onChange': change,
      'min': min,
      'max': max,
      if (divisions != null) 'divisions': divisions,
      if (label != null) 'label': label,
    };
  }

  /// Create a select widget (MCP UI DSL v1.0)
  static Map<String, dynamic> select({
    required String value,
    required List<Map<String, dynamic>> options,
    required Map<String, dynamic> change,
    String? label,
    String? placeholder,
  }) {
    return {
      'type': 'select',
      'value': value,
      'options': options,
      'onChange': change,
      if (label != null) 'label': label,
      if (placeholder != null) 'placeholder': placeholder,
    };
  }

  static Map<String, dynamic> numberField({
    required String label,
    required String value,
    required Map<String, dynamic> change, // MCP UI DSL callback
    double? min,
    double? max,
    double? step,
    String? placeholder,
    String? helperText,
    String? errorText,
    int? decimalPlaces,
    String? format,
    String? prefix,
    String? suffix,
    bool thousandSeparator = false,
    String? testId,
  }) {
    return {
      'type': 'numberField',
      'label': label,
      'value': value,
      'onChange': change,
      if (min != null) 'min': min,
      if (max != null) 'max': max,
      if (step != null) 'step': step,
      if (placeholder != null) 'placeholder': placeholder,
      if (helperText != null) 'helperText': helperText,
      if (errorText != null) 'errorText': errorText,
      if (decimalPlaces != null) 'decimalPlaces': decimalPlaces,
      if (format != null) 'format': format,
      if (prefix != null) 'prefix': prefix,
      if (suffix != null) 'suffix': suffix,
      'thousandSeparator': thousandSeparator,
      if (testId != null) 'testId': testId,
    };
  }

  static Map<String, dynamic> colorPicker({
    required String value,
    required Map<String, dynamic> change,
    String? label,
    bool enableAlpha = true,
    bool showAlpha = true,
    bool showLabel = true,
    String pickerType = 'wheel',
    bool enableHistory = false,
    List<String>? swatches,
    String? testId,
  }) {
    return {
      'type': 'colorPicker',
      'value': value,
      'onChange': change,
      if (label != null) 'label': label,
      'enableAlpha': enableAlpha,
      'showAlpha': showAlpha,
      'showLabel': showLabel,
      'pickerType': pickerType,
      'enableHistory': enableHistory,
      if (swatches != null) 'swatches': swatches,
      if (testId != null) 'testId': testId,
    };
  }

  static Map<String, dynamic> radioGroup({
    required String value,
    required List<Map<String, dynamic>> options,
    required Map<String, dynamic> change, // MCP UI DSL callback
    String? label,
    String orientation = 'vertical',
  }) {
    return {
      'type': 'radioGroup',
      'value': value,
      'options': options,
      'onChange': change,
      if (label != null) 'label': label,
      'orientation': orientation,
    };
  }

  static Map<String, dynamic> checkboxGroup({
    required String value,
    required List<Map<String, dynamic>> options,
    required Map<String, dynamic> change, // MCP UI DSL callback
    String? label,
    String orientation = 'vertical',
  }) {
    return {
      'type': 'checkboxGroup',
      'value': value,
      'options': options,
      'onChange': change,
      if (label != null) 'label': label,
      'orientation': orientation,
    };
  }

  static Map<String, dynamic> segmentedControl({
    required String value,
    required List<Map<String, dynamic>> options,
    required Map<String, dynamic> change, // MCP UI DSL callback
    String? label,
  }) {
    return {
      'type': 'segmentedControl',
      'value': value,
      'options': options,
      'onChange': change,
      if (label != null) 'label': label,
    };
  }

  static Map<String, dynamic> dateField({
    required String value,
    required Map<String, dynamic> change, // MCP UI DSL callback
    String? label,
    String? minDate,
    String? maxDate,
    String format = 'yyyy-MM-dd',
    String? placeholder,
  }) {
    return {
      'type': 'dateField',
      'value': value,
      'onChange': change,
      if (label != null) 'label': label,
      if (minDate != null) 'minDate': minDate,
      if (maxDate != null) 'maxDate': maxDate,
      'format': format,
      if (placeholder != null) 'placeholder': placeholder,
    };
  }

  static Map<String, dynamic> timeField({
    required String value,
    required Map<String, dynamic> change, // MCP UI DSL callback
    String? label,
    String format = 'HH:mm',
    bool use24HourFormat = true,
    String? placeholder,
  }) {
    return {
      'type': 'timeField',
      'value': value,
      'onChange': change,
      if (label != null) 'label': label,
      'format': format,
      'use24HourFormat': use24HourFormat,
      if (placeholder != null) 'placeholder': placeholder,
    };
  }

  static Map<String, dynamic> dateRangePicker({
    required String startDate,
    required String endDate,
    required Map<String, dynamic> change, // MCP UI DSL callback
    String? label,
    String? minDate,
    String? maxDate,
    String format = 'yyyy-MM-dd',
  }) {
    return {
      'type': 'dateRangePicker',
      'startDate': startDate,
      'endDate': endDate,
      'onChange': change,
      if (label != null) 'label': label,
      if (minDate != null) 'minDate': minDate,
      if (maxDate != null) 'maxDate': maxDate,
      'format': format,
    };
  }

  static Map<String, dynamic> rangeSlider({
    required String value,
    required Map<String, dynamic> change, // MCP UI DSL callback
    double min = 0,
    double max = 100,
    int? divisions,
    String? label,
  }) {
    return {
      'type': 'rangeSlider',
      'value': value,
      'onChange': change,
      'min': min,
      'max': max,
      if (divisions != null) 'divisions': divisions,
      if (label != null) 'label': label,
    };
  }

  // ===== Drag & Drop Widgets =====

  static Map<String, dynamic> draggable({
    required Map<String, dynamic> child,
    required Map<String, dynamic> feedback,
    dynamic data,
    Map<String, dynamic>? onDragStarted,
    Map<String, dynamic>? onDragCompleted,
    Map<String, dynamic>? onDragEnd,
    Map<String, dynamic>? childWhenDragging,
    String axis = 'both',
    bool affinity = true,
  }) {
    return {
      'type': 'draggable',
      'child': child,
      'feedback': feedback,
      if (data != null) 'data': data,
      if (onDragStarted != null) 'onDragStarted': onDragStarted,
      if (onDragCompleted != null) 'onDragCompleted': onDragCompleted,
      if (onDragEnd != null) 'onDragEnd': onDragEnd,
      if (childWhenDragging != null) 'childWhenDragging': childWhenDragging,
      'axis': axis,
      'affinity': affinity,
    };
  }

  static Map<String, dynamic> dragTarget({
    required Map<String, dynamic> builder,
    required Map<String, dynamic> drop,
    String? canDrop,
    Map<String, dynamic>? dragEnter,
    Map<String, dynamic>? dragLeave,
  }) {
    return {
      'type': 'dragTarget',
      'builder': builder,
      'onDrop': drop,
      if (canDrop != null) 'canDrop': canDrop,
      if (dragEnter != null) 'onDragEnter': dragEnter,
      if (dragLeave != null) 'onDragLeave': dragLeave,
    };
  }

  // ===== List Widgets =====

  /// Create a list widget (MCP UI DSL v1.0)
  static Map<String, dynamic> list({
    required String items,
    required Map<String, dynamic> itemTemplate,
    Map<String, dynamic>? itemTap,
    double spacing = 0,
    bool shrinkWrap = false,
    String orientation = 'vertical',
    Map<String, dynamic>? pagination,
  }) {
    return {
      'type': 'list',
      'items': items,
      'itemTemplate': itemTemplate,
      if (itemTap != null) 'onItemTap': itemTap,
      'spacing': spacing,
      'shrinkWrap': shrinkWrap,
      'orientation': orientation,
      if (pagination != null) 'pagination': pagination,
    };
  }

  /// Create a grid widget (MCP UI DSL v1.0)
  static Map<String, dynamic> grid({
    required String items,
    required Map<String, dynamic>
        itemTemplate, // MCP UI DSL callback uses 'itemTemplate'
    Map<String, dynamic>? itemTap,
    int crossAxisCount = 2,
    double mainAxisSpacing = 0,
    double crossAxisSpacing = 0,
    double childAspectRatio = 1.0,
  }) {
    return {
      'type': 'grid',
      'items': items,
      'itemTemplate': itemTemplate, // MCP UI DSL callback uses 'itemTemplate'
      if (itemTap != null) 'onItemTap': itemTap,
      'crossAxisCount': crossAxisCount,
      'mainAxisSpacing': mainAxisSpacing,
      'crossAxisSpacing': crossAxisSpacing,
      'childAspectRatio': childAspectRatio,
    };
  }

  /// Create a listItem (canonical per spec 17_Naming §17.2.1).
  /// [title] and [subtitle] accept either a String or a widget Map for rich content.
  static Map<String, dynamic> listItem({
    dynamic title,
    dynamic subtitle,
    Map<String, dynamic>? leading,
    Map<String, dynamic>? trailing,
    Map<String, dynamic>? click,
  }) {
    return {
      'type': 'listItem',
      if (title != null) 'title': title,
      if (subtitle != null) 'subtitle': subtitle,
      if (leading != null) 'leading': leading,
      if (trailing != null) 'trailing': trailing,
      if (click != null) 'onTap': click,
    };
  }

  /// Alias for listItem (legacy name per spec §17.3.1). Emits the canonical
  /// `'type': 'listItem'` to comply with §17.5.2 canonical emission.
  static Map<String, dynamic> listTile({
    dynamic title,
    dynamic subtitle,
    Map<String, dynamic>? leading,
    Map<String, dynamic>? trailing,
    Map<String, dynamic>? click,
  }) {
    return listItem(
      title: title,
      subtitle: subtitle,
      leading: leading,
      trailing: trailing,
      click: click,
    );
  }

  // ===== Navigation Widgets =====

  /// Create a header-bar widget (MCP UI DSL v1.0)
  static Map<String, dynamic> headerBar({
    required String title,
    List<Map<String, dynamic>>? actions,
    Map<String, dynamic>? leading,
    double elevation = 4,
  }) {
    return {
      'type': 'headerBar',
      'title': title,
      if (actions != null) 'actions': actions,
      if (leading != null) 'leading': leading,
      'elevation': elevation,
    };
  }

  /// Create a bottom-navigation widget (MCP UI DSL v1.0)
  static Map<String, dynamic> bottomNavigation({
    required List<Map<String, dynamic>> items,
    required int currentIndex,
    required Map<String, dynamic> change,
    String barType = 'fixed',
  }) {
    return {
      'type': 'bottomNavigation',
      'items': items,
      'currentIndex': currentIndex,
      'onChange': change,
      'barType': barType,
    };
  }

  /// Creates a drawer widget with arbitrary child content.
  /// For navigation-oriented drawers with item lists, use [drawerNavigation].
  static Map<String, dynamic> drawer({
    required Map<String, dynamic> child,
  }) {
    return {
      'type': 'drawer',
      'child': child,
    };
  }

  static Map<String, dynamic> floatingActionButton({
    required Map<String, dynamic> click,
    String? icon,
    String? label,
    String? tooltip,
  }) {
    return {
      'type': 'floatingActionButton',
      'onTap': click,
      if (icon != null) 'icon': icon,
      if (label != null) 'label': label,
      if (tooltip != null) 'tooltip': tooltip,
    };
  }

  // ===== Navigation Structure Helpers =====

  /// Creates a drawer with a navigation items list, optional header and footer.
  /// For drawers with arbitrary child content, use [MCPWidgets.drawer].
  static Map<String, dynamic> drawerNavigation({
    required List<Map<String, dynamic>> items,
    Map<String, dynamic>? header,
    Map<String, dynamic>? footer,
  }) {
    return {
      'type': 'drawer',
      'items': items,
      if (header != null) 'header': header,
      if (footer != null) 'footer': footer,
    };
  }

  /// Create a tabs navigation structure
  static Map<String, dynamic> tabsNavigation({
    required List<Map<String, dynamic>> tabs,
    int initialIndex = 0,
    String? tabBarPosition,
  }) {
    return {
      'type': 'tabs',
      'tabs': tabs,
      'initialIndex': initialIndex,
      if (tabBarPosition != null) 'tabBarPosition': tabBarPosition,
    };
  }

  /// Create a tab item for tabs navigation
  static Map<String, dynamic> tabItem({
    required String label,
    required Map<String, dynamic> content,
    String? icon,
  }) {
    return {
      'label': label,
      'content': content,
      if (icon != null) 'icon': icon,
    };
  }

  /// Create a navigation item
  static Map<String, dynamic> navigationItem({
    required String label,
    required String route,
    String? icon,
    List<Map<String, dynamic>>? children,
  }) {
    return {
      'label': label,
      'route': route,
      if (icon != null) 'icon': icon,
      if (children != null) 'children': children,
    };
  }

  // ===== Advanced Widgets =====

  /// Create a chart widget
  static Map<String, dynamic> chart({
    required String chartType,
    required List<Map<String, dynamic>> data,
    String? title,
    double? width,
    double? height,
    Map<String, dynamic>? options,
  }) {
    return {
      'type': 'chart',
      'chartType': chartType,
      'data': data,
      if (title != null) 'title': title,
      if (width != null) 'width': width,
      if (height != null) 'height': height,
      if (options != null) 'options': options,
    };
  }

  /// Create a map widget
  static Map<String, dynamic> map({
    required double latitude,
    required double longitude,
    double zoom = 10,
    List<Map<String, dynamic>>? markers,
    bool interactive = true,
    double? width,
    double? height,
  }) {
    return {
      'type': 'map',
      'latitude': latitude,
      'longitude': longitude,
      'zoom': zoom,
      if (markers != null) 'markers': markers,
      'interactive': interactive,
      if (width != null) 'width': width,
      if (height != null) 'height': height,
    };
  }

  /// Create a media player widget
  static Map<String, dynamic> mediaPlayer({
    required String source,
    String mediaType = 'video',
    bool autoplay = false,
    bool controls = true,
    bool loop = false,
    double? width,
    double? height,
  }) {
    return {
      'type': 'mediaPlayer',
      'source': source,
      'mediaType': mediaType,
      'autoplay': autoplay,
      'controls': controls,
      'loop': loop,
      if (width != null) 'width': width,
      if (height != null) 'height': height,
    };
  }

  /// Create a calendar widget
  static Map<String, dynamic> calendar({
    String view = 'month',
    String? selectedDate,
    String? firstDate,
    String? lastDate,
    Map<String, dynamic>? change,
    List<Map<String, dynamic>>? events,
    bool showHeader = true,
    double? width,
    double? height,
  }) {
    return {
      'type': 'calendar',
      'view': view,
      if (selectedDate != null) 'selectedDate': selectedDate,
      if (firstDate != null) 'firstDate': firstDate,
      if (lastDate != null) 'lastDate': lastDate,
      if (change != null) 'onChange': change,
      if (events != null) 'events': events,
      'showHeader': showHeader,
      if (width != null) 'width': width,
      if (height != null) 'height': height,
    };
  }

  /// Create a tree widget. [data] accepts a binding string or a literal list.
  static Map<String, dynamic> tree({
    required dynamic data,
    bool expandAll = false,
    bool showLines = true,
    double? width,
    double? height,
  }) {
    return {
      'type': 'tree',
      'data': data,
      'expandAll': expandAll,
      'showLines': showLines,
      if (width != null) 'width': width,
      if (height != null) 'height': height,
    };
  }

  // ===== Action Builders =====

  /// Create a tool action (MCP UI DSL v1.0 spec)
  static Map<String, dynamic> toolAction(
    String tool, {
    Map<String, dynamic>? params,
    Map<String, dynamic>? onSuccess,
    Map<String, dynamic>? onError,
    String? id,
    String? bindResult,
    int? timeoutMs,
    Map<String, dynamic>? onTimeout,
    bool? cancellable,
    Map<String, dynamic>? onCancel,
    Object? loading,
  }) {
    return {
      'type': 'tool',
      'tool': tool,
      if (params != null) 'params': params,
      if (onSuccess != null) 'onSuccess': onSuccess,
      if (onError != null) 'onError': onError,
      if (id != null) 'id': id,
      if (bindResult != null) 'bindResult': bindResult,
      if (timeoutMs != null) 'timeout': timeoutMs,
      if (onTimeout != null) 'onTimeout': onTimeout,
      if (cancellable != null) 'cancellable': cancellable,
      if (onCancel != null) 'onCancel': onCancel,
      if (loading != null) 'loading': loading,
    };
  }

  /// Create a state action (MCP UI DSL v1.0 spec)
  static Map<String, dynamic> stateAction({
    required String action,
    String? binding,
    @Deprecated('Use binding instead') String? path,
    dynamic value,
    num? amount,
    int? index,
  }) {
    final effectiveBinding = binding ?? path;
    return {
      'type': 'state',
      'action': action,
      if (effectiveBinding != null) 'binding': effectiveBinding,
      if (value != null) 'value': value,
      if (amount != null) 'amount': amount,
      if (index != null) 'index': index,
    };
  }

  /// Create a navigation action (MCP UI DSL v1.0 spec)
  static Map<String, dynamic> navigationAction({
    required String action,
    String? route,
    Map<String, dynamic>? params,
    Object? index,
    Map<String, dynamic>? transition,
    String? url,
    String? target,
  }) {
    return {
      'type': 'navigation',
      'action': action,
      if (route != null) 'route': route,
      if (params != null) 'params': params,
      if (index != null) 'index': index,
      if (transition != null) 'transition': transition,
      if (url != null) 'url': url,
      if (target != null) 'target': target,
    };
  }

  /// Ask the host to identify the current viewer (spec §8.9.3).
  ///
  /// Takes no credentials and returns none. The result reports `outcome` from
  /// a closed vocabulary — `promoted`, `declined`, `unavailable`, `failed` —
  /// because a document that cannot tell `declined` from `unavailable` cannot
  /// phrase either honestly: one invites a second try, the other must stop
  /// asking.
  static Map<String, dynamic> identityPromoteAction({
    Map<String, dynamic>? onSuccess,
    Map<String, dynamic>? onError,
  }) {
    return {
      'type': 'identity.promote',
      if (onSuccess != null) 'onSuccess': onSuccess,
      if (onError != null) 'onError': onError,
    };
  }

  /// Return to `guest`, or end the session where the host requires
  /// identification (spec §8.9.3).
  static Map<String, dynamic> identityReleaseAction({
    Map<String, dynamic>? onSuccess,
    Map<String, dynamic>? onError,
  }) {
    return {
      'type': 'identity.release',
      if (onSuccess != null) 'onSuccess': onSuccess,
      if (onError != null) 'onError': onError,
    };
  }

  /// The grouped form of the identity actions (§17.3.4): the subsystem is the
  /// type and the operation goes in `action`.
  ///
  /// `identityPromoteAction` / `identityReleaseAction` above emit the dotted
  /// spellings, which are what the spec's own examples use and what every
  /// runtime accepts. This emits the canonical shape for a caller that wants
  /// it — without it the grouped form was the one thing in §17.2.2 the
  /// generator could not produce.
  static Map<String, dynamic> identityAction({
    required String action,
    Map<String, dynamic>? onSuccess,
    Map<String, dynamic>? onError,
  }) {
    return {
      'type': 'identity',
      'action': action,
      if (onSuccess != null) 'onSuccess': onSuccess,
      if (onError != null) 'onError': onError,
    };
  }

  /// Names the origin serving a definition (spec §1.9, `Origin` primitive).
  ///
  /// Deliberately open in the spec — `{connection: id}` is the shape defined
  /// today and others may follow without changing any document that uses it,
  /// which is why this takes the id rather than a sealed enum.
  static Map<String, dynamic> origin(String connectionId) {
    return {'connection': connectionId};
  }

  /// A declared MCP resource (v1.5, 03 §3.5.6): read while the page or
  /// application that declares it is mounted, and read as
  /// `{{resources.<name>.value}}`. With [subscribe] the server keeps sending
  /// its changes.
  static Map<String, dynamic> declaredResource({
    required String uri,
    bool subscribe = false,
    Object? onUpdate,
    Object? onError,
  }) =>
      {
        'uri': uri,
        if (subscribe) 'subscribe': true,
        if (onUpdate != null) 'onUpdate': onUpdate,
        if (onError != null) 'onError': onError,
      };

  /// Reads the declared resource [name] again (v1.5, 04 §4.5).
  static Map<String, dynamic> refreshResource(
    String name, {
    Map<String, dynamic>? onSuccess,
    Map<String, dynamic>? onError,
  }) =>
      {
        'type': 'resource',
        'action': 'refresh',
        'name': name,
        if (onSuccess != null) 'onSuccess': onSuccess,
        if (onError != null) 'onError': onError,
      };

  /// Create a resource action (MCP UI DSL v1.0 spec)
  static Map<String, dynamic> resourceAction({
    required String uri,
    String action = 'subscribe',
    String? binding,
    @Deprecated('Use binding instead') String? target,
    bool? autoUnsubscribe,
    Map<String, dynamic>? onSubscriptionError,
    Map<String, dynamic>? onSuccess,
    @Deprecated('Not part of the DSL: a subscription delivers its updates')
    Duration? refreshInterval,
    @Deprecated('Not part of the DSL: bind the value and read the binding')
    Map<String, dynamic>? onUpdate,
    Map<String, dynamic>? onError,
  }) {
    final effectiveBinding = binding ?? target;
    return {
      'type': 'resource',
      'action': action,
      'uri': uri,
      if (effectiveBinding != null) 'binding': effectiveBinding,
      if (autoUnsubscribe != null) 'autoUnsubscribe': autoUnsubscribe,
      if (onSubscriptionError != null)
        'onSubscriptionError': onSubscriptionError,
      if (onSuccess != null) 'onSuccess': onSuccess,
      if (refreshInterval != null)
        'refreshInterval': refreshInterval.inMilliseconds,
      if (onUpdate != null) 'onUpdate': onUpdate,
      if (onError != null) 'onError': onError,
    };
  }

  /// Create a batch action (MCP UI DSL v1.0 spec)
  static Map<String, dynamic> batchAction({
    required List<Map<String, dynamic>> actions,
    bool? sequential,
    bool? stopOnError,
  }) {
    return {
      'type': 'batch',
      'actions': actions,
      if (sequential != null) 'sequential': sequential,
      if (stopOnError != null) 'stopOnError': stopOnError,
    };
  }

  /// [action] as one a `cancel` action may end (spec § 4.15): a group, a
  /// `client.*` action or a `resource` read. [id] is what the `cancel`
  /// names, the action's type where it is left out; [onCancel] runs when it
  /// is cancelled.
  static Map<String, dynamic> withCancellation(
    Map<String, dynamic> action, {
    String? id,
    Map<String, dynamic>? onCancel,
  }) {
    return {
      ...action,
      'cancellable': true,
      if (id != null) 'id': id,
      if (onCancel != null) 'onCancel': onCancel,
    };
  }

  /// Create a conditional action (MCP UI DSL v1.0 spec)
  static Map<String, dynamic> conditionalAction({
    required String condition,
    required Map<String, dynamic> then,
    Map<String, dynamic>? orElse,
  }) {
    return {
      'type': 'conditional',
      'condition': condition,
      'then': then,
      if (orElse != null) 'else': orElse,
    };
  }

  /// Run several actions concurrently (spec § 4 — `parallel`).
  static Map<String, dynamic> parallelAction({
    required List<Map<String, dynamic>> actions,
    Map<String, dynamic>? onAllComplete,
    Map<String, dynamic>? onAnyError,
  }) {
    return {
      'type': 'parallel',
      'actions': actions,
      if (onAllComplete != null) 'onAllComplete': onAllComplete,
      if (onAnyError != null) 'onAnyError': onAnyError,
    };
  }

  /// Run several actions in declared order (spec § 4 — `sequence`).
  static Map<String, dynamic> sequenceAction({
    required List<Map<String, dynamic>> actions,
    bool? stopOnError,
    Map<String, dynamic>? onComplete,
  }) {
    return {
      'type': 'sequence',
      'actions': actions,
      if (stopOnError != null) 'stopOnError': stopOnError,
      if (onComplete != null) 'onComplete': onComplete,
    };
  }

  /// Cancel a previously-dispatched in-flight action: [actionId] is its `id`,
  /// or the tool name of a tool action that has none.
  /// Spec § 4 — `cancel`.
  static Map<String, dynamic> cancelAction({required String actionId}) {
    return {'type': 'cancel', 'target': actionId};
  }

  /// Show a transient notification (spec § 4 — `notification`).
  static Map<String, dynamic> notificationAction({
    required String message,
    String? severity,
    int? durationMs,
    String? position,
    Map<String, dynamic>? action,
  }) {
    return {
      'type': 'notification',
      'message': message,
      if (severity != null) 'severity': severity,
      if (durationMs != null) 'duration': durationMs,
      if (position != null) 'position': position,
      if (action != null) 'action': action,
    };
  }

  /// Animate the widget whose id is [target] (spec § 4.10, § 16.2): a
  /// ready-made [animation], or one [property] driven [from] a value [to]
  /// another.
  static Map<String, dynamic> animationAction({
    required String target,
    String? animation,
    String? property,
    Object? from,
    Object? to,
    int? durationMs,
    Object? curve,
    int? delayMs,
    Object? repeat,
    bool? reverse,
    Map<String, dynamic>? onComplete,
    @Deprecated('Not part of the DSL')
    Map<String, dynamic>? params,
  }) {
    return {
      'type': 'animation',
      'target': target,
      if (animation != null) 'animation': animation,
      if (property != null) 'property': property,
      if (from != null) 'from': from,
      if (to != null) 'to': to,
      if (durationMs != null) 'duration': durationMs,
      if (curve != null) 'curve': curve,
      if (delayMs != null) 'delay': delayMs,
      if (repeat != null) 'repeat': repeat,
      if (reverse != null) 'reverse': reverse,
      if (onComplete != null) 'onComplete': onComplete,
      if (params != null) 'params': params,
    };
  }

  /// Open a dialog declared elsewhere (spec § 4 — `dialog`).
  static Map<String, dynamic> dialogAction({
    required Map<String, dynamic> dialog,
    Map<String, dynamic>? onDismiss,
  }) {
    return {
      'type': 'dialog',
      'dialog': dialog,
      if (onDismiss != null) 'onDismiss': onDismiss,
    };
  }

  /// Submit the enclosing `form` (spec § 4.22).
  ///
  /// Form-scoped: the widget carrying it resolves it against the nearest
  /// `form` ancestor, so it never reaches the action dispatcher. With no
  /// `form` above it there is nothing to submit.
  static Map<String, dynamic> submitAction() {
    return {'type': 'submit'};
  }

  /// Emit a named in-document event (spec § 4.23).
  ///
  /// The runtime writes [data] to `_events.<event>.data` and a timestamp to
  /// `_events.<event>.timestamp`; listeners read those paths like any other
  /// state.
  static Map<String, dynamic> eventAction({
    required String event,
    Object? data,
  }) {
    return {
      'type': 'event',
      'event': event,
      if (data != null) 'data': data,
    };
  }

  /// Ask the host to take payment for a declared item
  /// (spec § 4.24 — Payment Profile).
  ///
  /// There is no provider or address parameter because the document does not
  /// choose them: the host assembles the payment address against the payment
  /// surface it is configured for (spec § 7.3.5).
  ///
  /// [seller] is omitted where the receiving party is not the document's to
  /// name — a document served by a device, where the host resolves the party
  /// by verifying that device's identity (§ 4.24.2).
  ///
  /// [amount] is for items the payment surface prices as customer-entered
  /// only — a tip, a donation, a counter total (§ 4.24.3). Major units,
  /// greater than zero. Every other item is priced beside the item.
  ///
  /// [onSuccess] fires when the person comes back from the payment surface —
  /// which is not the same as having paid (§ 4.24.4). Anything of value it
  /// releases has to be confirmed server-side.
  static Map<String, dynamic> paymentAction({
    required String itemId,
    String? seller,
    num? amount,
    Map<String, dynamic>? onSuccess,
    Map<String, dynamic>? onError,
  }) {
    if (amount != null && amount <= 0) {
      throw ArgumentError.value(amount, 'amount', 'must be greater than zero');
    }
    return {
      'type': 'payment',
      if (seller != null) 'seller': seller,
      'itemId': itemId,
      if (amount != null) 'amount': amount,
      if (onSuccess != null) 'onSuccess': onSuccess,
      if (onError != null) 'onError': onError,
    };
  }

  /// Ask the host where this device is, once (spec § 4.25).
  ///
  /// [precision] is a **ceiling**, not a preference (§ 4.25.2): the host may
  /// answer coarser and never finer. `coarse` is the default because most
  /// questions are — an author who needs a building says so, and that is the
  /// place anyone can weigh the ask.
  ///
  /// There is no continuous form to emit. § 4.25 defines one question and one
  /// answer, and a document that could follow someone is a different power
  /// from one that can ask where they are.
  ///
  /// [onError] receives a refusal too (`LOCATION_DENIED`). A document should
  /// stay usable without a position: one that cannot be submitted because
  /// someone declined has made the ask mandatory after the fact.
  static Map<String, dynamic> locationAction({
    String precision = 'coarse',
    Map<String, dynamic>? onSuccess,
    Map<String, dynamic>? onError,
  }) {
    if (precision != 'coarse' && precision != 'fine') {
      throw ArgumentError.value(
        precision,
        'precision',
        'must be "coarse" or "fine" (spec § 4.25.2)',
      );
    }
    return {
      'type': 'location',
      'precision': precision,
      if (onSuccess != null) 'onSuccess': onSuccess,
      if (onError != null) 'onError': onError,
    };
  }

  /// Revoke previously-granted client permissions
  /// (spec § 4.14 — canonical grouped `permission` form).
  ///
  /// Prefer this over [permissionRevokeAction], which emits the § 17.3.4
  /// legacy dotted spelling.
  static Map<String, dynamic> permissionAction({
    required List<String> permissions,
    String action = 'revoke',
    Map<String, dynamic>? onComplete,
  }) {
    return {
      'type': 'permission',
      'action': action,
      'permissions': permissions,
      if (onComplete != null) 'onComplete': onComplete,
    };
  }

  /// Revoke a previously-granted client permission
  /// (spec § 8.4.6 — `permission.revoke`).
  static Map<String, dynamic> permissionRevokeAction({
    required String permission,
  }) {
    return {'type': 'permission.revoke', 'permission': permission};
  }

  /// Play a sound (spec § 4.9a — `sound.play`).
  ///
  /// [source] is an asset reference: a URL, a `bundle://` path, a `data:`
  /// payload — the same forms an image takes.
  static Map<String, dynamic> soundPlayAction({
    required String source,
    String? id,
    double? volume,
    bool? loop,
    Map<String, dynamic>? onError,
  }) {
    return {
      'type': 'sound.play',
      'source': source,
      if (id != null) 'id': id,
      if (volume != null) 'volume': volume,
      if (loop != null) 'loop': loop,
      if (onError != null) 'onError': onError,
    };
  }

  /// Stop a playing sound (spec § 4.9a — `sound.stop`).
  ///
  /// With no [id] every sound started by `sound.play` stops.
  static Map<String, dynamic> soundStopAction({String? id}) {
    return {
      'type': 'sound.stop',
      if (id != null) 'id': id,
    };
  }

  /// Start playback on the `mediaPlayer` carrying [id] (spec § 4.9b).
  static Map<String, dynamic> mediaPlayAction({required String id}) {
    return {'type': 'media.play', 'id': id};
  }

  /// Pause the `mediaPlayer` carrying [id] (spec § 4.9b).
  static Map<String, dynamic> mediaPauseAction({required String id}) {
    return {'type': 'media.pause', 'id': id};
  }

  /// Play or pause the `mediaPlayer` carrying [id], whichever it is not
  /// doing (spec § 4.9b).
  static Map<String, dynamic> mediaToggleAction({required String id}) {
    return {'type': 'media.toggle', 'id': id};
  }

  /// Move playback to [position] seconds (spec § 4.9b).
  static Map<String, dynamic> mediaSeekAction({
    required String id,
    required num position,
  }) {
    return {'type': 'media.seek', 'id': id, 'position': position};
  }

  // ===== Client Action Builders (spec § 8.2) =====

  /// Read or write OS clipboard (spec § 8.2.3 — `client.clipboard`).
  static Map<String, dynamic> clientClipboardAction({
    required String operation,
    Object? value,
  }) {
    return {
      'type': 'client.clipboard',
      'params': {
        'action': operation,
        if (value != null) 'content': value,
      },
    };
  }

  /// Show a host-native notification (spec § 8.2.3 — `client.notification`).
  static Map<String, dynamic> clientNotificationAction({
    required String title,
    String? body,
    String? icon,
  }) {
    return {
      'type': 'client.notification',
      'title': title,
      if (body != null) 'body': body,
      if (icon != null) 'icon': icon,
    };
  }

  /// Read a key from local storage (spec § 8.2.4 — `client.storage.get`).
  /// The result is stored at the state path [binding], which the action
  /// writes as `bindResult`.
  static Map<String, dynamic> clientStorageGetAction({
    required String key,
    String? binding,
  }) {
    return {
      'type': 'client.storage.get',
      'key': key,
      if (binding != null) 'bindResult': binding,
    };
  }

  /// Write a key to local storage (spec § 8.2.4 — `client.storage.set`).
  static Map<String, dynamic> clientStorageSetAction({
    required String key,
    required dynamic value,
  }) {
    return {'type': 'client.storage.set', 'key': key, 'value': value};
  }

  /// Remove a key from local storage
  /// (spec § 8.2.4 — `client.storage.remove`).
  static Map<String, dynamic> clientStorageRemoveAction({
    required String key,
  }) {
    return {'type': 'client.storage.remove', 'key': key};
  }

  // ===== Theme Builders =====

  /// Create a complete 1.3 theme definition map (M3 14-domain).
  static Map<String, dynamic> theme({
    String mode = 'system',
    Map<String, dynamic>? color,
    Map<String, dynamic>? typography,
    Map<String, dynamic>? spacing,
    Map<String, dynamic>? shape,
    Map<String, dynamic>? elevation,
    Map<String, dynamic>? motion,
    Map<String, dynamic>? density,
    Map<String, dynamic>? breakpoints,
    Map<String, dynamic>? border,
    Map<String, dynamic>? opacity,
    Map<String, dynamic>? focusRing,
    Map<String, dynamic>? zIndex,
    Map<String, dynamic>? component,
    Map<String, dynamic>? light,
    Map<String, dynamic>? dark,
  }) {
    final theme = <String, dynamic>{
      'mode': mode,
    };

    if (color != null) theme['color'] = color;
    if (typography != null) theme['typography'] = typography;
    if (spacing != null) theme['spacing'] = spacing;
    if (shape != null) theme['shape'] = shape;
    if (elevation != null) theme['elevation'] = elevation;
    if (motion != null) theme['motion'] = motion;
    if (density != null) theme['density'] = density;
    if (breakpoints != null) theme['breakpoints'] = breakpoints;
    if (border != null) theme['border'] = border;
    if (opacity != null) theme['opacity'] = opacity;
    if (focusRing != null) theme['focusRing'] = focusRing;
    if (zIndex != null) theme['zIndex'] = zIndex;
    if (component != null) theme['component'] = component;

    if (light != null) theme['light'] = light;
    if (dark != null) theme['dark'] = dark;

    return theme;
  }

  /// Build a 1.3 [color] block (Material 3 28-role) — accepts only the
  /// values you want to override, falling back to seed-derived defaults
  /// at runtime when [seed] is provided.
  static Map<String, dynamic> themeColors({
    String? seed,
    String? primary,
    String? onPrimary,
    String? primaryContainer,
    String? onPrimaryContainer,
    String? secondary,
    String? onSecondary,
    String? secondaryContainer,
    String? onSecondaryContainer,
    String? tertiary,
    String? onTertiary,
    String? tertiaryContainer,
    String? onTertiaryContainer,
    String? error,
    String? onError,
    String? errorContainer,
    String? onErrorContainer,
    String? surface,
    String? onSurface,
    String? onSurfaceVariant,
    String? surfaceTint,
    String? surfaceBright,
    String? surfaceDim,
    String? surfaceContainerLowest,
    String? surfaceContainerLow,
    String? surfaceContainer,
    String? surfaceContainerHigh,
    String? surfaceContainerHighest,
    String? outline,
    String? outlineVariant,
    String? inverseSurface,
    String? onInverseSurface,
    String? inversePrimary,
    String? scrim,
    String? shadow,
    String? success,
    String? onSuccess,
    String? warning,
    String? onWarning,
    String? info,
    String? onInfo,
    Map<String, dynamic>? stateLayer,
  }) {
    final out = <String, dynamic>{};
    void put(String k, Object? v) {
      if (v != null) out[k] = v;
    }

    put('seed', seed);
    put('primary', primary);
    put('onPrimary', onPrimary);
    put('primaryContainer', primaryContainer);
    put('onPrimaryContainer', onPrimaryContainer);
    put('secondary', secondary);
    put('onSecondary', onSecondary);
    put('secondaryContainer', secondaryContainer);
    put('onSecondaryContainer', onSecondaryContainer);
    put('tertiary', tertiary);
    put('onTertiary', onTertiary);
    put('tertiaryContainer', tertiaryContainer);
    put('onTertiaryContainer', onTertiaryContainer);
    put('error', error);
    put('onError', onError);
    put('errorContainer', errorContainer);
    put('onErrorContainer', onErrorContainer);
    put('surface', surface);
    put('onSurface', onSurface);
    put('onSurfaceVariant', onSurfaceVariant);
    put('surfaceTint', surfaceTint);
    put('surfaceBright', surfaceBright);
    put('surfaceDim', surfaceDim);
    put('surfaceContainerLowest', surfaceContainerLowest);
    put('surfaceContainerLow', surfaceContainerLow);
    put('surfaceContainer', surfaceContainer);
    put('surfaceContainerHigh', surfaceContainerHigh);
    put('surfaceContainerHighest', surfaceContainerHighest);
    put('outline', outline);
    put('outlineVariant', outlineVariant);
    put('inverseSurface', inverseSurface);
    put('onInverseSurface', onInverseSurface);
    put('inversePrimary', inversePrimary);
    put('scrim', scrim);
    put('shadow', shadow);
    put('success', success);
    put('onSuccess', onSuccess);
    put('warning', warning);
    put('onWarning', onWarning);
    put('info', info);
    put('onInfo', onInfo);
    put('stateLayer', stateLayer);
    return out;
  }

  /// Build a 1.3 typography block (Material 3 — 15 role).
  ///
  /// Roles: `displayLarge/Medium/Small`, `headlineLarge/Medium/Small`,
  /// `titleLarge/Medium/Small`, `bodyLarge/Medium/Small`,
  /// `labelLarge/Medium/Small`. Defaults follow M3 type scale.
  static Map<String, dynamic> themeTypography({
    Map<String, dynamic>? displayLarge,
    Map<String, dynamic>? displayMedium,
    Map<String, dynamic>? displaySmall,
    Map<String, dynamic>? headlineLarge,
    Map<String, dynamic>? headlineMedium,
    Map<String, dynamic>? headlineSmall,
    Map<String, dynamic>? titleLarge,
    Map<String, dynamic>? titleMedium,
    Map<String, dynamic>? titleSmall,
    Map<String, dynamic>? bodyLarge,
    Map<String, dynamic>? bodyMedium,
    Map<String, dynamic>? bodySmall,
    Map<String, dynamic>? labelLarge,
    Map<String, dynamic>? labelMedium,
    Map<String, dynamic>? labelSmall,
  }) {
    Map<String, dynamic> ts(num size, String w, num lh, num spacing) => {
          'fontSize': size,
          'fontWeight': w,
          'lineHeight': lh,
          'letterSpacing': spacing
        };
    return {
      'displayLarge': displayLarge ?? ts(57, 'regular', 64, -0.25),
      'displayMedium': displayMedium ?? ts(45, 'regular', 52, 0),
      'displaySmall': displaySmall ?? ts(36, 'regular', 44, 0),
      'headlineLarge': headlineLarge ?? ts(32, 'regular', 40, 0),
      'headlineMedium': headlineMedium ?? ts(28, 'regular', 36, 0),
      'headlineSmall': headlineSmall ?? ts(24, 'regular', 32, 0),
      'titleLarge': titleLarge ?? ts(22, 'medium', 28, 0),
      'titleMedium': titleMedium ?? ts(16, 'medium', 24, 0.15),
      'titleSmall': titleSmall ?? ts(14, 'medium', 20, 0.1),
      'bodyLarge': bodyLarge ?? ts(16, 'regular', 24, 0.5),
      'bodyMedium': bodyMedium ?? ts(14, 'regular', 20, 0.25),
      'bodySmall': bodySmall ?? ts(12, 'regular', 16, 0.4),
      'labelLarge': labelLarge ?? ts(14, 'medium', 20, 0.1),
      'labelMedium': labelMedium ?? ts(12, 'medium', 16, 0.5),
      'labelSmall': labelSmall ?? ts(11, 'medium', 16, 0.5),
    };
  }

  /// Build a 1.3 spacing block (8pt grid · 9 primitives + 4 layout aliases).
  ///
  /// Wire keys for 2xl/3xl/4xl follow MCP UI DSL canonical form.
  static Map<String, dynamic> themeSpacing({
    num xxs = 2,
    num xs = 4,
    num sm = 8,
    num md = 16,
    num lg = 24,
    num xl = 32,
    num xxl = 48,
    num xxxl = 64,
    num xxxxl = 96,
    num? screenPadding,
    num? cardPadding,
    num? sectionGap,
    num? inlineGap,
  }) {
    final m = <String, dynamic>{
      'xxs': xxs,
      'xs': xs,
      'sm': sm,
      'md': md,
      'lg': lg,
      'xl': xl,
      '2xl': xxl,
      '3xl': xxxl,
      '4xl': xxxxl,
    };
    if (screenPadding != null) m['screenPadding'] = screenPadding;
    if (cardPadding != null) m['cardPadding'] = cardPadding;
    if (sectionGap != null) m['sectionGap'] = sectionGap;
    if (inlineGap != null) m['inlineGap'] = inlineGap;
    return m;
  }

  /// Build a 1.3 shape block (Material 3 — 7 family + per-corner override).
  static Map<String, dynamic> themeShape({
    Object none = 0,
    Object extraSmall = 4,
    Object small = 8,
    Object medium = 12,
    Object large = 16,
    Object extraLarge = 28,
    Object full = 9999,
  }) {
    return {
      'none': none,
      'extraSmall': extraSmall,
      'small': small,
      'medium': medium,
      'large': large,
      'extraLarge': extraLarge,
      'full': full,
    };
  }

  /// Build a 1.3 elevation block (Material 3 — 6 levels: 0/1/3/6/8/12).
  static Map<String, dynamic> themeElevation({
    num level0Shadow = 0,
    num level1Shadow = 1,
    num level2Shadow = 3,
    num level3Shadow = 6,
    num level4Shadow = 8,
    num level5Shadow = 12,
    String? tint,
  }) {
    Map<String, dynamic> level(num shadow) =>
        tint == null ? {'shadow': shadow} : {'shadow': shadow, 'tint': tint};
    return {
      'level0': level(level0Shadow),
      'level1': level(level1Shadow),
      'level2': level(level2Shadow),
      'level3': level(level3Shadow),
      'level4': level(level4Shadow),
      'level5': level(level5Shadow),
    };
  }

  // ===== Style Builders =====

  /// A `TextStyle` map. Line height goes out as `lineHeight`, the canonical
  /// name (spec 1.4 §5.4.2): below 16 a multiplier of `fontSize`, 16 and
  /// above logical px.
  ///
  /// [height] is the legacy name (§17.3.2) and always a multiplier. It is
  /// accepted and written as `lineHeight` — as the same multiplier when below
  /// 16, or converted to px when [fontSize] is known — and only kept as
  /// `height` when neither form can carry it. [lineHeight] wins when both are
  /// given.
  static Map<String, dynamic> textStyle({
    double? fontSize,
    String? fontWeight,
    String? fontStyle,
    String? color,
    double? letterSpacing,
    double? wordSpacing,
    double? lineHeight,
    @Deprecated('Use lineHeight — the canonical name (spec 1.4 §17.3.2)')
    double? height,
    String? decoration,
  }) {
    final canonical = lineHeight ??
        (height == null
            ? null
            : height < 16
                ? height
                : fontSize != null
                    ? height * fontSize
                    : null);
    return {
      if (fontSize != null) 'fontSize': fontSize,
      if (fontWeight != null) 'fontWeight': fontWeight,
      if (fontStyle != null) 'fontStyle': fontStyle,
      if (color != null) 'color': color,
      if (letterSpacing != null) 'letterSpacing': letterSpacing,
      if (wordSpacing != null) 'wordSpacing': wordSpacing,
      if (canonical != null) 'lineHeight': canonical,
      if (canonical == null && height != null) 'height': height,
      if (decoration != null) 'decoration': decoration,
    };
  }

  static Map<String, dynamic> edgeInsets({
    double? all,
    double? horizontal,
    double? vertical,
    double? left,
    double? top,
    double? right,
    double? bottom,
  }) {
    if (all != null) {
      return {'all': all};
    }

    final insets = <String, dynamic>{};
    if (horizontal != null) insets['horizontal'] = horizontal;
    if (vertical != null) insets['vertical'] = vertical;
    if (left != null) insets['left'] = left;
    if (top != null) insets['top'] = top;
    if (right != null) insets['right'] = right;
    if (bottom != null) insets['bottom'] = bottom;

    return insets;
  }

  static Map<String, dynamic> decoration({
    String? color,
    double? borderRadius,
    Map<String, dynamic>? border,
    List<Map<String, dynamic>>? boxShadow,
    Map<String, dynamic>? gradient,
  }) {
    return {
      if (color != null) 'color': color,
      if (borderRadius != null) 'borderRadius': borderRadius,
      if (border != null) 'border': border,
      if (boxShadow != null) 'boxShadow': boxShadow,
      if (gradient != null) 'gradient': gradient,
    };
  }

  static Map<String, dynamic> border({
    String? color,
    double width = 1,
    String style = 'solid',
  }) {
    return {
      if (color != null) 'color': color,
      'width': width,
      'style': style,
    };
  }

  // ===== Helper Methods =====

  /// Convert definition to pretty JSON string
  static String toPrettyJson(Map<String, dynamic> definition) {
    const encoder = JsonEncoder.withIndent('  ');
    return encoder.convert(definition);
  }

  /// Create binding expression
  static String binding(String path) => '{{$path}}';

  /// Create local state binding
  static String localState(String path) => '{{local.$path}}';

  /// Create app state binding
  static String appState(String path) => '{{app.$path}}';

  /// Create theme binding expression
  static String themeBinding(String path) => '{{theme.$path}}';

  /// Create conditional expression
  static String conditional(String condition, String ifTrue, String ifFalse) {
    return '{{$condition ? $ifTrue : $ifFalse}}';
  }

  /// Create a computed property binding
  static String computed(String expression) => '{{$expression}}';

  /// Create a route state binding
  static String routeState(String path) => '{{route.$path}}';

  /// Create a user preference binding
  static String preference(String key) => '{{preferences.$key}}';

  // ===== Theme Binding Helpers =====

  /// Get theme color binding (M3 28-role slot: `primary`, `surface`, ...).
  static String themeColor(String slot) => themeBinding('color.$slot');

  /// Get theme typography binding (e.g. `('bodyLarge', 'fontSize')`).
  static String themeTypographyProperty(String role, String property) =>
      themeBinding('typography.$role.$property');

  /// Get theme spacing binding (`xxs/xs/sm/md/lg/xl/2xl/3xl/4xl`).
  static String themeSpacingValue(String token) =>
      themeBinding('spacing.$token');

  /// Get theme shape binding
  /// (`none/extraSmall/small/medium/large/extraLarge/full`).
  static String themeShapeValue(String family) => themeBinding('shape.$family');

  /// Get theme elevation binding (`level0/level1/level2/level3/level4/level5`).
  static String themeElevationValue(String level) =>
      themeBinding('elevation.$level.shadow');

  // ===== Size Unit Helpers =====

  /// Create a percentage size
  static String percent(double value) => '$value%';

  /// Create a viewport width size
  static String vw(double value) => '${value}vw';

  /// Create a viewport height size
  static String vh(double value) => '${value}vh';

  /// Create a size with unit
  static dynamic size(double value, {String? unit}) {
    if (unit == null) return value;
    switch (unit) {
      case '%':
        return percent(value);
      case 'vw':
        return vw(value);
      case 'vh':
        return vh(value);
      default:
        return value;
    }
  }

  // ===== Event Helpers =====

  /// Create an event value binding
  static String eventValue() => '{{event.value}}';

  /// Create an event index binding
  static String eventIndex() => '{{event.index}}';

  /// Create an event checked binding
  static String eventChecked() => '{{event.checked}}';

  /// Create an event data binding
  static String eventData(String field) => '{{event.$field}}';

  // ===== Route Helpers =====

  /// Create a route definition with parameters
  static Map<String, dynamic> route({
    required String path,
    required Map<String, dynamic> page,
    List<String>? params,
    Map<String, dynamic>? guards,
  }) {
    return {
      'path': path,
      'page': page,
      if (params != null) 'params': params,
      if (guards != null) 'guards': guards,
    };
  }

  /// Create a route parameter binding expression
  static String routeParam(String paramName) {
    return '{{route.params.$paramName}}';
  }

  /// Create a route query parameter binding expression
  static String routeQuery(String queryName) {
    return '{{route.query.$queryName}}';
  }

  // ===== Lifecycle Helpers =====

  /// Create lifecycle hooks for a page
  static Map<String, dynamic> lifecycle({
    List<Map<String, dynamic>>? onInit,
    List<Map<String, dynamic>>? onDestroy,
    List<Map<String, dynamic>>? onResume,
    List<Map<String, dynamic>>? onPause,
  }) {
    return {
      if (onInit != null) 'onInit': onInit,
      if (onDestroy != null) 'onDestroy': onDestroy,
      if (onResume != null) 'onResume': onResume,
      if (onPause != null) 'onPause': onPause,
    };
  }

  /// Create an onInit lifecycle hook
  static Map<String, dynamic> onInit(List<Map<String, dynamic>> actions) {
    return {'onInit': actions};
  }

  /// Create an onDestroy lifecycle hook
  static Map<String, dynamic> onDestroy(List<Map<String, dynamic>> actions) {
    return {'onDestroy': actions};
  }

  /// Create an onResume lifecycle hook
  static Map<String, dynamic> onResume(List<Map<String, dynamic>> actions) {
    return {'onResume': actions};
  }

  /// Create an onPause lifecycle hook
  static Map<String, dynamic> onPause(List<Map<String, dynamic>> actions) {
    return {'onPause': actions};
  }

  // ===== Accessibility Helpers =====

  /// Add accessibility properties to a widget (platform-agnostic naming per P3)
  static Map<String, dynamic> withAccessibility(
    Map<String, dynamic> widget, {
    String? label,
    String? role,
    String? description,
    bool? hidden,
    String? live,
    // Legacy parameter names for backward compatibility
    @Deprecated('Use label instead') String? ariaLabel,
    @Deprecated('Use role instead') String? ariaRole,
    @Deprecated('Use description instead') String? ariaDescription,
    @Deprecated('Use hidden instead') bool? ariaHidden,
    @Deprecated('Use live instead') String? ariaLive,
  }) {
    final updatedWidget = Map<String, dynamic>.from(widget);

    // Platform-agnostic names (preferred)
    final effectiveLabel = label ?? ariaLabel;
    final effectiveRole = role ?? ariaRole;
    final effectiveDescription = description ?? ariaDescription;
    final effectiveHidden = hidden ?? ariaHidden;
    final effectiveLive = live ?? ariaLive;

    if (effectiveLabel != null) updatedWidget['label'] = effectiveLabel;
    if (effectiveRole != null) updatedWidget['role'] = effectiveRole;
    if (effectiveDescription != null) {
      updatedWidget['description'] = effectiveDescription;
    }
    if (effectiveHidden != null) updatedWidget['hidden'] = effectiveHidden;
    if (effectiveLive != null) updatedWidget['live'] = effectiveLive;

    return updatedWidget;
  }

  /// Create an accessible button
  static Map<String, dynamic> accessibleButton({
    required String label,
    required Map<String, dynamic> click,
    String? accessibilityLabel,
    String? accessibilityRole = 'button',
    String variant = 'elevated',
    String? icon,
    bool disabled = false,
  }) {
    return withAccessibility(
      button(
        label: label,
        click: click,
        variant: variant,
        icon: icon,
        disabled: disabled,
      ),
      label: accessibilityLabel ?? label,
      role: accessibilityRole,
    );
  }

  /// Create an accessible text input
  static Map<String, dynamic> accessibleTextInput({
    required String label,
    required String value,
    required Map<String, dynamic> change,
    String? accessibilityLabel,
    String? accessibilityRole = 'textbox',
    String? accessibilityDescription,
    String? placeholder,
    String? helperText,
    String? errorText,
    bool obscureText = false,
    int? maxLines,
  }) {
    return withAccessibility(
      textInput(
        label: label,
        value: value,
        change: change,
        placeholder: placeholder,
        helperText: helperText,
        errorText: errorText,
        obscureText: obscureText,
        maxLines: maxLines,
      ),
      label: accessibilityLabel ?? label,
      role: accessibilityRole,
      description: accessibilityDescription ?? helperText,
    );
  }

  // ===== Validation Helpers =====

  /// Create validation rules
  static Map<String, dynamic> validation({
    bool? required,
    int? minLength,
    int? maxLength,
    String? pattern,
    String? message,
    double? min,
    double? max,
    String? email,
    String? url,
    List<String>? oneOf,
  }) {
    final rules = <String, dynamic>{};

    if (required != null) rules['required'] = required;
    if (minLength != null) rules['minLength'] = minLength;
    if (maxLength != null) rules['maxLength'] = maxLength;
    if (pattern != null) rules['pattern'] = pattern;
    if (message != null) rules['message'] = message;
    if (min != null) rules['min'] = min;
    if (max != null) rules['max'] = max;
    if (email != null) rules['email'] = email;
    if (url != null) rules['url'] = url;
    if (oneOf != null) rules['oneOf'] = oneOf;

    return rules;
  }

  /// Create a required field validation
  static Map<String, dynamic> requiredValidation({String? message}) {
    return validation(
      required: true,
      message: message ?? 'This field is required',
    );
  }

  /// Create an email validation
  static Map<String, dynamic> emailValidation({String? message}) {
    return validation(
      email: 'true',
      message: message ?? 'Please enter a valid email',
    );
  }

  // ===== I18n Helpers =====

  /// Create an i18n string reference
  static String i18n(String key, {Map<String, String>? args}) {
    if (args == null || args.isEmpty) {
      return 'i18n:$key';
    }

    // Format: i18n:key:arg1=value1,arg2=value2
    final argString = args.entries.map((e) => '${e.key}=${e.value}').join(',');
    return 'i18n:$key:$argString';
  }

  /// Create an i18n configuration
  static Map<String, dynamic> i18nConfig({
    required List<String> locales,
    required String defaultLocale,
    required Map<String, Map<String, String>> translations,
  }) {
    return {
      'locales': locales,
      'defaultLocale': defaultLocale,
      'translations': translations,
    };
  }

  /// Create translations for a locale
  static Map<String, dynamic> i18nTranslations(
      Map<String, dynamic> translations) {
    return translations;
  }

  /// Create a text widget with i18n support
  static Map<String, dynamic> i18nText(
    String key, {
    Map<String, String>? args,
    Map<String, dynamic>? style,
    String? textAlign,
    int? maxLines,
    String? overflow,
  }) {
    return text(
      i18n(key, args: args),
      style: style,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
    );
  }

  /// Create a button with i18n label
  static Map<String, dynamic> i18nButton({
    required String labelKey,
    Map<String, String>? labelArgs,
    required Map<String, dynamic> click,
    String variant = 'elevated',
    String? icon,
    bool disabled = false,
  }) {
    return button(
      label: i18n(labelKey, args: labelArgs),
      click: click,
      variant: variant,
      icon: icon,
      disabled: disabled,
    );
  }

  // ===== Core Model Converters =====

  /// Convert application JSON to ApplicationConfig.
  ///
  /// Kept because it is public API; `ApplicationConfig` itself is deprecated
  /// in favour of `ApplicationDefinition`, which is typed rather than a bag of
  /// maps. Callers should move over — this stays so moving is their decision
  /// and not a breaking change made for them.
  @Deprecated(
      'Use ApplicationDefinition; this returns the untyped legacy shape')
  // ignore: deprecated_member_use
  static core.ApplicationConfig applicationConfig({
    required String title,
    required String version,
    required Map<String, dynamic> routes,
    String initialRoute = '/',
    Map<String, dynamic>? theme,
    Map<String, dynamic>? navigation,
    Map<String, dynamic>? state,
  }) {
    // ignore: deprecated_member_use
    return core.ApplicationConfig(
      title: title,
      version: version,
      routes: routes,
      initialRoute: initialRoute,
      theme: theme,
      navigation: navigation,
      state: state,
    );
  }

  /// Convert page JSON to PageConfig.
  ///
  /// Same standing as [applicationConfig]: public API returning a deprecated
  /// untyped shape. `PageDefinition` is the typed replacement.
  @Deprecated('Use PageDefinition; this returns the untyped legacy shape')
  // ignore: deprecated_member_use
  static core.PageConfig pageConfig({
    required String title,
    required Map<String, dynamic> content,
    String? route,
    Map<String, dynamic>? state,
    Map<String, dynamic>? lifecycle,
    Map<String, dynamic>? themeOverride,
  }) {
    // ignore: deprecated_member_use
    return core.PageConfig(
      title: title,
      content: content,
      route: route,
      state: state,
      lifecycle: lifecycle,
      themeOverride: themeOverride,
    );
  }

  /// Build a 1.3 [core.ThemeDefinition] from a JSON map covering any of the
  /// 14 M3 token domains (color, typography, spacing, shape, elevation, motion,
  /// density, breakpoints, border, opacity, focusRing, zIndex, component) plus
  /// optional `light` / `dark` mode-specific overrides.
  static core.ThemeDefinition themeDefinition({
    String mode = 'system',
    Map<String, dynamic>? color,
    Map<String, dynamic>? typography,
    Map<String, dynamic>? spacing,
    Map<String, dynamic>? shape,
    Map<String, dynamic>? elevation,
    Map<String, dynamic>? motion,
    Map<String, dynamic>? density,
    Map<String, dynamic>? breakpoints,
    Map<String, dynamic>? border,
    Map<String, dynamic>? opacity,
    Map<String, dynamic>? focusRing,
    Map<String, dynamic>? zIndex,
    Map<String, dynamic>? component,
    Map<String, dynamic>? light,
    Map<String, dynamic>? dark,
  }) {
    final json = <String, dynamic>{'mode': mode};
    if (color != null) json['color'] = color;
    if (typography != null) json['typography'] = typography;
    if (spacing != null) json['spacing'] = spacing;
    if (shape != null) json['shape'] = shape;
    if (elevation != null) json['elevation'] = elevation;
    if (motion != null) json['motion'] = motion;
    if (density != null) json['density'] = density;
    if (breakpoints != null) json['breakpoints'] = breakpoints;
    if (border != null) json['border'] = border;
    if (opacity != null) json['opacity'] = opacity;
    if (focusRing != null) json['focusRing'] = focusRing;
    if (zIndex != null) json['zIndex'] = zIndex;
    if (component != null) json['component'] = component;
    if (light != null) json['light'] = light;
    if (dark != null) json['dark'] = dark;
    return core.ThemeDefinition.fromJson(json);
  }

  // ===== Convenience Aliases (for backward compatibility) =====

  /// Alias for linear with vertical direction
  static Map<String, dynamic> column({
    required List<Map<String, dynamic>> children,
    String distribution = 'start',
    String alignment = 'center',
    double? gap,
    bool wrap = false,
  }) {
    return linear(
      children: children,
      direction: 'vertical',
      distribution: distribution,
      alignment: alignment,
      gap: gap,
      wrap: wrap,
    );
  }

  /// Alias for linear with horizontal direction
  static Map<String, dynamic> row({
    required List<Map<String, dynamic>> children,
    String distribution = 'start',
    String alignment = 'center',
    double? gap,
    bool wrap = false,
  }) {
    return linear(
      children: children,
      direction: 'horizontal',
      distribution: distribution,
      alignment: alignment,
      gap: gap,
      wrap: wrap,
    );
  }

  /// Alias for box widget
  static Map<String, dynamic> container({
    Map<String, dynamic>? child,
    double? width,
    double? height,
    Map<String, dynamic>? padding,
    Map<String, dynamic>? margin,
    Map<String, dynamic>? decoration,
    String? color,
  }) {
    return box(
      child: child,
      width: width,
      height: height,
      padding: padding,
      margin: margin,
      decoration: decoration,
      color: color,
    );
  }

  /// Alias for headerBar widget
  static Map<String, dynamic> appBar({
    required String title,
    List<Map<String, dynamic>>? actions,
    Map<String, dynamic>? leading,
    double elevation = 4,
  }) {
    return headerBar(
      title: title,
      actions: actions,
      leading: leading,
      elevation: elevation,
    );
  }

  // ===== Confirmation =====

  /// The client action [action] with a confirmation put to the person
  /// before it is performed (spec 04 §4.12).
  ///
  /// With [message] the host asks that sentence (`confirmMessage`); without
  /// one it asks in its own words (`requireConfirmation`). The window is the
  /// host's: an action that is not confirmed fails with `CANCELED`, and on a
  /// host that supplies no confirmation the action is not performed and
  /// fails with `UNSUPPORTED`, so pair it with an `onError`.
  static Map<String, dynamic> withConfirmation(
    Map<String, dynamic> action, {
    String? message,
  }) {
    return {
      ...action,
      if (message != null)
        'confirmMessage': message
      else
        'requireConfirmation': true,
    };
  }

  // ===== v1.1 Client Action Helpers =====

  /// Generate client.selectFile action (v1.1)
  static Map<String, dynamic> clientSelectFile({
    String? title,
    List<Map<String, dynamic>>? filters,
    String? defaultPath,
    bool multiple = false,
    Map<String, dynamic>? onSuccess,
    Map<String, dynamic>? onError,
  }) {
    return {
      'type': 'client.selectFile',
      if (title != null) 'title': title,
      if (filters != null) 'filters': filters,
      if (defaultPath != null) 'defaultPath': defaultPath,
      'multiple': multiple,
      if (onSuccess != null) 'onSuccess': onSuccess,
      if (onError != null) 'onError': onError,
    };
  }

  /// Generate client.readFile action (v1.1)
  ///
  /// [offset] and [length] select a byte range, for text and `base64` reads
  /// alike; left out, the read starts at byte 0 and runs to the end of the
  /// file.
  static Map<String, dynamic> clientReadFile({
    required String path,
    String encoding = 'utf-8',
    int? offset,
    int? length,
    Map<String, dynamic>? onSuccess,
    Map<String, dynamic>? onError,
  }) {
    return {
      'type': 'client.readFile',
      'path': path,
      'encoding': encoding,
      if (offset != null) 'offset': offset,
      if (length != null) 'length': length,
      if (onSuccess != null) 'onSuccess': onSuccess,
      if (onError != null) 'onError': onError,
    };
  }

  /// Generate client.writeFile action (v1.1)
  static Map<String, dynamic> clientWriteFile({
    required String path,
    required Object content,
    String? confirmMessage,
    Map<String, dynamic>? onSuccess,
    Map<String, dynamic>? onError,
  }) {
    return {
      'type': 'client.writeFile',
      'path': path,
      'content': content,
      if (confirmMessage != null) 'confirmMessage': confirmMessage,
      if (onSuccess != null) 'onSuccess': onSuccess,
      if (onError != null) 'onError': onError,
    };
  }

  /// Generate client.saveFile action (save-as dialog) (v1.1)
  static Map<String, dynamic> clientSaveFile({
    required Object content,
    String? defaultName,
    List<Map<String, dynamic>>? filters,
    Map<String, dynamic>? onSuccess,
    Map<String, dynamic>? onError,
  }) {
    return {
      'type': 'client.saveFile',
      'content': content,
      if (defaultName != null) 'fileName': defaultName,
      if (filters != null) 'filters': filters,
      if (onSuccess != null) 'onSuccess': onSuccess,
      if (onError != null) 'onError': onError,
    };
  }

  /// Generate client.listFiles action (v1.1)
  static Map<String, dynamic> clientListFiles({
    required String path,
    String? pattern,
    bool recursive = false,
    Map<String, dynamic>? onSuccess,
    Map<String, dynamic>? onError,
  }) {
    return {
      'type': 'client.listFiles',
      'path': path,
      if (pattern != null) 'pattern': pattern,
      'recursive': recursive,
      if (onSuccess != null) 'onSuccess': onSuccess,
      if (onError != null) 'onError': onError,
    };
  }

  /// Generate client.httpRequest action (v1.1)
  ///
  /// [responseType] (`json`, `text` or `base64`) sets the form of
  /// `event.data`; left out, the response content type decides.
  static Map<String, dynamic> clientHttpRequest({
    required String url,
    String method = 'GET',
    Map<String, String>? headers,
    dynamic body,
    String? responseType,
    Map<String, dynamic>? onSuccess,
    Map<String, dynamic>? onError,
  }) {
    return {
      'type': 'client.httpRequest',
      'url': url,
      'method': method,
      if (headers != null) 'headers': headers,
      if (body != null) 'body': body,
      if (responseType != null) 'responseType': responseType,
      if (onSuccess != null) 'onSuccess': onSuccess,
      if (onError != null) 'onError': onError,
    };
  }

  /// Generate client.getSystemInfo action (v1.1)
  static Map<String, dynamic> clientGetSystemInfo({
    List<String>? properties,
    Map<String, dynamic>? onSuccess,
    Map<String, dynamic>? onError,
  }) {
    return {
      'type': 'client.getSystemInfo',
      if (properties != null) 'properties': properties,
      if (onSuccess != null) 'onSuccess': onSuccess,
      if (onError != null) 'onError': onError,
    };
  }

  /// Generate client.exec action (v1.1)
  static Map<String, dynamic> clientExec({
    required String command,
    List<String>? args,
    String? cwd,
    int? timeout,
    bool requireConfirmation = true,
    Map<String, dynamic>? onSuccess,
    Map<String, dynamic>? onError,
  }) {
    return {
      'type': 'client.exec',
      'command': command,
      if (args != null) 'args': args,
      if (cwd != null) 'cwd': cwd,
      if (timeout != null) 'timeout': timeout,
      'requireConfirmation': requireConfirmation,
      if (onSuccess != null) 'onSuccess': onSuccess,
      if (onError != null) 'onError': onError,
    };
  }

  // ===== v1.1 Permission Helpers =====

  /// Generate permissions declaration for screen/page level (v1.1)
  static Map<String, dynamic> permissions({
    Map<String, dynamic>? file,
    Map<String, dynamic>? network,
    Map<String, dynamic>? system,
  }) {
    return {
      'permissions': {
        if (file != null) 'file': file,
        if (network != null) 'network': network,
        if (system != null) 'system': system,
      },
    };
  }

  /// Marks a declared permission category with when it is asked for
  /// (spec 08 §8.4.2): `upfront` when the page opens, `justInTime` when its
  /// first action fires, `contextual` when the page's own UI calls for it.
  ///
  /// ```dart
  /// MCPUIJsonGenerator.filePermissions(
  ///   read: MCPUIJsonGenerator.withRequestTiming(
  ///       {'paths': ['./data']}, 'upfront'),
  /// );
  /// ```
  static Map<String, dynamic> withRequestTiming(
    Map<String, dynamic> category,
    String timing,
  ) {
    return {...category, 'requestTiming': timing};
  }

  /// Generate file permission definition (v1.1)
  static Map<String, dynamic> filePermissions({
    Map<String, dynamic>? read,
    Map<String, dynamic>? write,
  }) {
    return {
      if (read != null) 'read': read,
      if (write != null) 'write': write,
    };
  }

  /// Generate network permission definition (v1.1)
  static Map<String, dynamic> networkPermissions({
    Map<String, dynamic>? http,
    Map<String, dynamic>? websocket,
  }) {
    return {
      if (http != null) 'http': http,
      if (websocket != null) 'websocket': websocket,
    };
  }

  /// Generate system permission definition (v1.1)
  ///
  /// [clipboard], [notification] and [microphone] (since v1.5) are declared
  /// with `true`, or with an object where they carry a field of their own:
  /// `{'requestTiming': 'upfront'}`, and for the microphone
  /// `{'requireConfirmation': false}` (spec 08 §8.4.2).
  static Map<String, dynamic> systemPermissions({
    List<String>? info,
    Map<String, dynamic>? exec,
    Object? clipboard,
    Object? notification,
    Object? microphone,
  }) {
    return {
      if (info != null) 'info': info,
      if (exec != null) 'exec': exec,
      if (clipboard != null) 'clipboard': clipboard,
      if (notification != null) 'notification': notification,
      if (microphone != null) 'microphone': microphone,
    };
  }

  /// Generate permissionPrompt widget definition (v1.1)
  static Map<String, dynamic> permissionPrompt({
    required List<String> permissions,
    String? title,
    String? message,
    bool? remember,
  }) {
    return {
      'type': 'permissionPrompt',
      'permissions': permissions,
      if (title != null) 'title': title,
      if (message != null) 'message': message,
      if (remember != null) 'remember': remember,
    };
  }

  // ===== v1.1 Channel Helpers =====

  /// Generate channels declaration for screen/page level (v1.1)
  static Map<String, dynamic> channels(
      Map<String, Map<String, dynamic>> channelDefs) {
    return {
      'channels': channelDefs,
    };
  }

  /// Generate client.watchFile channel definition (spec § 8.6.2)
  static Map<String, dynamic> watchFileChannel({
    required String path,
    List<String>? events,
  }) {
    return {
      'type': 'client.watchFile',
      'params': {
        'path': path,
        if (events != null) 'events': events,
      },
    };
  }

  /// Generate client.watchDirectory channel definition (spec § 8.6.2)
  static Map<String, dynamic> watchDirectoryChannel({
    required String path,
    bool recursive = false,
    List<String>? events,
  }) {
    return {
      'type': 'client.watchDirectory',
      'params': {
        'path': path,
        'recursive': recursive,
        if (events != null) 'events': events,
      },
    };
  }

  /// Generate client.systemMonitor channel definition (spec § 8.6.2)
  static Map<String, dynamic> systemMonitorChannel({
    required List<String> metrics,
    int interval = 1000,
  }) {
    return {
      'type': 'client.systemMonitor',
      'params': {
        'metrics': metrics,
        'interval': interval,
      },
    };
  }

  /// Generate client.poll channel definition (spec § 8.6.2)
  static Map<String, dynamic> pollChannel({
    required Map<String, dynamic> action,
    required int interval,
    String? binding,
  }) {
    return {
      'type': 'client.poll',
      'params': {
        'action': action,
        'interval': interval,
      },
      if (binding != null) 'binding': binding,
    };
  }

  /// Generate client.websocket channel definition (spec § 8.6.2)
  static Map<String, dynamic> websocketChannel({
    required String url,
    List<String>? protocols,
    Map<String, String>? headers,
  }) {
    return {
      'type': 'client.websocket',
      'url': url,
      if (protocols != null || headers != null)
        'params': {
          if (protocols != null) 'protocols': protocols,
          if (headers != null) 'headers': headers,
        },
    };
  }

  /// Generate a channel action: `type: "channel"` with the bare operation
  /// `start` / `stop` / `restart` / `toggle` / `send` (spec § 4.13).
  /// [payload] is what `send` sends: any JSON value or a binding.
  static Map<String, dynamic> channelAction({
    required String channel,
    required String action,
    Object? payload,
  }) {
    return {
      'type': 'channel',
      'action': action.replaceFirst('channel.', ''),
      'channel': channel,
      if (payload != null) 'data': payload,
    };
  }

  // ===== v1.1 Client Binding Helpers =====

  /// Client data binding (v1.1)
  static String clientBinding(String path) => '{{client.$path}}';

  /// Client working directory binding (v1.1)
  static String clientWorkingDirectory() => '{{client.workingDirectory}}';

  /// Client user name binding (v1.1)
  static String clientUserName() => '{{client.userName}}';

  /// Client platform binding (v1.1)
  static String clientPlatform() => '{{client.platform}}';

  /// Client locale binding (v1.1)
  static String clientLocale() => '{{client.locale}}';

  /// Client theme property binding (v1.1)
  static String clientTheme(String property) => '{{client.theme.$property}}';

  /// Permission state binding (v1.1)
  static String permissionBinding(String path) => '{{permissions.$path}}';

  /// Channel data binding (v1.1)
  static String channelBinding(String name, String property) =>
      '{{channels.$name.$property}}';

  // ===== v1.3 Widgets =====

  /// Create a canvas widget (v1.3)
  static Map<String, dynamic> canvas({
    required double width,
    required double height,
    required List<Map<String, dynamic>> commands,
    String? backgroundColor,
  }) {
    return {
      'type': 'canvas',
      'width': width,
      'height': height,
      'commands': commands,
      if (backgroundColor != null) 'backgroundColor': backgroundColor,
    };
  }

  /// Create an opacity widget (v1.3)
  static Map<String, dynamic> opacity({
    required double opacity,
    required Map<String, dynamic> child,
    bool? animated,
    int? duration,
    String? curve,
  }) {
    return {
      'type': 'opacity',
      'opacity': opacity,
      'child': child,
      if (animated != null) 'animated': animated,
      if (duration != null) 'duration': duration,
      if (curve != null) 'curve': curve,
    };
  }

  /// Create a transform widget (v1.3)
  static Map<String, dynamic> transform({
    required Map<String, dynamic> child,
    double? rotate,
    dynamic scale,
    Map<String, dynamic>? translate,
    Map<String, dynamic>? origin,
    bool? animated,
    int? duration,
    String? curve,
  }) {
    return {
      'type': 'transform',
      'child': child,
      if (rotate != null) 'rotate': rotate,
      if (scale != null) 'scale': scale,
      if (translate != null) 'translate': translate,
      if (origin != null) 'origin': origin,
      if (animated != null) 'animated': animated,
      if (duration != null) 'duration': duration,
      if (curve != null) 'curve': curve,
    };
  }

  // ------------------------------------------------------------------
  // Phase 1-5 shared primitives — builder helpers for the cross-schema
  // primitives declared under `configs/_primitive/`. Each emits a JSON
  // map matching the spec's $defs body so authors don't have to write
  // raw maps when composing decoration / motion / navigation blocks.
  // ------------------------------------------------------------------

  /// Spec § Gradient — `linear` / `radial` / `sweep` shader.
  static Map<String, dynamic> gradient({
    required String type,
    required List<String> colors,
    List<num>? stops,
    String? begin,
    String? end,
    String? center,
    num? radius,
    num? startAngle,
    num? endAngle,
    String? tileMode,
  }) {
    return <String, dynamic>{
      'type': type,
      'colors': colors,
      if (stops != null) 'stops': stops,
      if (begin != null) 'begin': begin,
      if (end != null) 'end': end,
      if (center != null) 'center': center,
      if (radius != null) 'radius': radius,
      if (startAngle != null) 'startAngle': startAngle,
      if (endAngle != null) 'endAngle': endAngle,
      if (tileMode != null) 'tileMode': tileMode,
    };
  }

  /// Spec § BackgroundImage — image fill behind a box.
  static Map<String, dynamic> backgroundImage({
    required String image,
    String? fit,
    String? alignment,
    num? opacity,
    Map<String, dynamic>? colorFilter,
    String? repeat,
  }) {
    return <String, dynamic>{
      'image': image,
      if (fit != null) 'fit': fit,
      if (alignment != null) 'alignment': alignment,
      if (opacity != null) 'opacity': opacity,
      if (colorFilter != null) 'colorFilter': colorFilter,
      if (repeat != null) 'repeat': repeat,
    };
  }

  /// Spec § NavigationStyle — visual styling for a nav surface
  /// (drawer / rail / tabs / bottomBar). Used by
  /// `NavigationConfig.style` and `NavItem.style`.
  static Map<String, dynamic> navigationStyle({
    String? backgroundColor,
    Map<String, dynamic>? backgroundImage,
    String? indicatorColor,
    dynamic indicatorShape,
    String? dividerColor,
    num? dividerThickness,
    num? dividerIndent,
    Map<String, dynamic>? labelStyle,
    Map<String, dynamic>? iconStyle,
    String? selectedColor,
    String? unselectedColor,
    num? elevation,
  }) {
    return <String, dynamic>{
      if (backgroundColor != null) 'backgroundColor': backgroundColor,
      if (backgroundImage != null) 'backgroundImage': backgroundImage,
      if (indicatorColor != null) 'indicatorColor': indicatorColor,
      if (indicatorShape != null) 'indicatorShape': indicatorShape,
      if (dividerColor != null) 'dividerColor': dividerColor,
      if (dividerThickness != null) 'dividerThickness': dividerThickness,
      if (dividerIndent != null) 'dividerIndent': dividerIndent,
      if (labelStyle != null) 'labelStyle': labelStyle,
      if (iconStyle != null) 'iconStyle': iconStyle,
      if (selectedColor != null) 'selectedColor': selectedColor,
      if (unselectedColor != null) 'unselectedColor': unselectedColor,
      if (elevation != null) 'elevation': elevation,
    };
  }

  /// Spec § RouteTransition — per-route page transition style.
  /// Attached to a `RouteValue` via `{ page, transition }` or to a
  /// navigate action via the `transition` field.
  static Map<String, dynamic> routeTransition({
    required String style,
    num? duration,
    String? curve,
    String? axis,
    bool? reverse,
  }) {
    return <String, dynamic>{
      'style': style,
      if (duration != null) 'duration': duration,
      if (curve != null) 'curve': curve,
      if (axis != null) 'axis': axis,
      if (reverse != null) 'reverse': reverse,
    };
  }
}
