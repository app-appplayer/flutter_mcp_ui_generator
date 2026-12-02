import 'package:test/test.dart';
import 'package:flutter_mcp_ui_generator/flutter_mcp_ui_generator.dart';

void main() {
  group('MCPUIWidgetBuilders (auto-generated)', () {
    test('button — required label only', () {
      final m = MCPUIWidgetBuilders.button(label: 'OK');

      expect(m['type'], equals('button'));
      expect(m['label'], equals('OK'));
      expect(m.containsKey('variant'), isFalse);
    });

    test('button — optional fields are present when supplied', () {
      final m = MCPUIWidgetBuilders.button(
        label: 'Save',
        variant: 'filled',
        onTap: {'type': 'tool', 'tool': 'persist'},
      );

      expect(m['variant'], equals('filled'));
      expect(m['onTap'], isA<Map>());
    });

    test('text — required text', () {
      final m = MCPUIWidgetBuilders.text(text: 'Hello');
      expect(m['type'], equals('text'));
      expect(m['text'], equals('Hello'));
    });

    test('linear — vertical column with children', () {
      final m = MCPUIWidgetBuilders.linear(
        direction: 'vertical',
        children: [
          MCPUIWidgetBuilders.text(text: 'a'),
          MCPUIWidgetBuilders.text(text: 'b'),
        ],
      );

      expect(m['type'], equals('linear'));
      expect(m['direction'], equals('vertical'));
      expect((m['children'] as List).length, equals(2));
    });

    test('canvas — no parameters (empty-properties widget)', () {
      final m = MCPUIWidgetBuilders.canvas();
      expect(m, equals({'type': 'canvas'}));
    });

    test('alertDialog — onClose accepted as optional', () {
      final m = MCPUIWidgetBuilders.alertDialog(
        title: 'Delete?',
        onClose: {'type': 'state', 'action': 'set'},
      );

      expect(m['type'], equals('alertDialog'));
      expect(m['onClose'], isA<Map>());
    });

    test('reserved-word property name is escaped on the param side',
        () {
      // `conditional` widget has properties `else` / `switch` / `default`
      // — Dart reserved words. The generated method must accept them
      // under sanitised names but still emit the canonical map keys.
      final m = MCPUIWidgetBuilders.conditional(
        condition: '{{count > 0}}',
        then: {'type': 'text', 'text': 'positive'},
        else_: {'type': 'text', 'text': 'zero or negative'},
      );

      expect(m['type'], equals('conditional'));
      expect(m['then'], isA<Map>());
      expect(m['else'], isA<Map>());
    });

    test('every method produces a map with `type` discriminator', () {
      // Spot-check a representative cross-section. `row` / `column`
      // are aliases of `linear` and live only on the runtime side;
      // the generator emits the canonical name. `box` exposes width
      // / height / decoration; its single-`child` slot lives on the
      // yaml `children:` block (not under `properties:`) and is not
      // synthesised as a builder param yet.
      final samples = <Map<String, dynamic>>[
        MCPUIWidgetBuilders.linear(
            direction: 'horizontal',
            children: [MCPUIWidgetBuilders.text(text: 'a')]),
        MCPUIWidgetBuilders.icon(icon: 'home'),
        MCPUIWidgetBuilders.padding(
            padding: 16,
            child: MCPUIWidgetBuilders.text(text: 'p')),
        MCPUIWidgetBuilders.center(child: MCPUIWidgetBuilders.text(text: 'c')),
        MCPUIWidgetBuilders.box(width: 200, height: 80),
      ];
      for (final m in samples) {
        expect(m['type'], isA<String>());
        expect((m['type'] as String).isNotEmpty, isTrue);
      }
    });
  });
  group('nested and list-item properties', () {
    test('a dotted property is written into the object it names', () {
      final m = MCPUIWidgetBuilders.chart(
        chartType: 'line',
        data: const {'labels': <String>[], 'datasets': <Object>[]},
        options_legend_position: 'bottom',
        options_yAxis_min: 400,
        options_curve: 'monotone',
      );
      expect(m['options'], {
        'legend': {'position': 'bottom'},
        'yAxis': {'min': 400},
        'curve': 'monotone',
      });
      expect(m.keys.where((k) => k.contains('.')), isEmpty,
          reason: 'a flat "options.legend.position" key is read by nobody');
    });

    test('it merges with an object passed whole, without changing it', () {
      final options = <String, dynamic>{
        'responsive': false,
        'legend': {'position': 'top'},
      };
      final m = MCPUIWidgetBuilders.chart(
        chartType: 'bar',
        data: const <Object>[],
        options: options,
        options_legend_position: 'none',
      );
      expect(m['options'], {
        'responsive': false,
        'legend': {'position': 'none'},
      });
      expect(options['legend'], {'position': 'top'});
    });

    test('list-item fields are not parameters and emit no keys', () {
      final m = MCPUIWidgetBuilders.dataTable(
        columns: const [
          {'key': 'name', 'label': 'Name'},
        ],
        rows: const <Object>[],
      );
      expect(m['columns'], hasLength(1));
      expect(m.keys.where((k) => k.contains('[]')), isEmpty);
    });
  });

  group('input builders take the §2.6.0 shared rows', () {
    test('binding, value, enabled and onChange are parameters', () {
      final m = MCPUIWidgetBuilders.numberStepper(
        binding: 'seats',
        value: 2,
        enabled: false,
        onChange: {'type': 'state', 'action': 'set', 'binding': 'last'},
        min: 1,
      );
      expect(m['binding'], 'seats');
      expect(m['value'], 2);
      expect(m['enabled'], false);
      expect(m['onChange'], isA<Map>());
    });
  });

  group('a property of several types takes any of them', () {
    test('numberField.thousandSeparator is string | boolean', () {
      expect(MCPUIWidgetBuilders.numberField(thousandSeparator: true)
          ['thousandSeparator'], true);
      expect(MCPUIWidgetBuilders.numberField(thousandSeparator: ' ')
          ['thousandSeparator'], ' ');
    });

    test('button.size is string | number', () {
      expect(MCPUIWidgetBuilders.button(label: 'Go', size: 'large')['size'],
          'large');
      expect(MCPUIWidgetBuilders.button(label: 'Go', size: 48)['size'], 48);
    });
  });
}
