import 'package:test/test.dart';
import 'package:flutter_mcp_ui_generator/flutter_mcp_ui_generator.dart';

void main() {
  test('withRequestTiming marks a declared category', () {
    final read = MCPUIJsonGenerator.withRequestTiming({
      'paths': ['./data'],
    }, 'upfront');

    expect(read, {
      'paths': ['./data'],
      'requestTiming': 'upfront',
    });
  });

  // TC-109, TC-111, TC-112, TC-113: Static method references for actions
  group('Actions', () {
    test('withConfirmation carries the sentence to put to the person', () {
      final action = MCPUIJsonGenerator.withConfirmation(
        MCPUIJsonGenerator.clientWriteFile(path: '/a.txt', content: 'x'),
        message: 'Save it?',
      );

      expect(action['type'], equals('client.writeFile'));
      expect(action['confirmMessage'], equals('Save it?'));
      expect(action.containsKey('requireConfirmation'), isFalse);
    });

    test('withConfirmation with no sentence asks in the host\'s words', () {
      final action = MCPUIJsonGenerator.withConfirmation(
        MCPUIJsonGenerator.clientReadFile(path: '/a.txt'),
      );

      expect(action['type'], equals('client.readFile'));
      expect(action['requireConfirmation'], isTrue);
      expect(action.containsKey('confirmMessage'), isFalse);
    });

    // TC-109: toolAction (static method reference)
    test('toolAction', () {
      final action = MCPUIJsonGenerator.toolAction(
        'submitForm',
        params: {'data': 'test'},
      );

      expect(action['type'], equals('tool'));
      expect(action['tool'], equals('submitForm'));
      expect(action['params'], isA<Map>());
    });

    test('stateAction', () {
      final action = MCPUIJsonGenerator.stateAction(
        action: 'set',
        binding: 'user.name',
        value: 'John',
      );

      expect(action['type'], equals('state'));
      expect(action['action'], equals('set'));
      expect(action['binding'], equals('user.name'));
      expect(action['value'], equals('John'));
    });

    test('navigationAction', () {
      final action = MCPUIJsonGenerator.navigationAction(
        action: 'push',
        route: '/details',
        params: {'id': '123'},
      );

      expect(action['type'], equals('navigation'));
      expect(action['action'], equals('push'));
      expect(action['route'], equals('/details'));
      expect(action['params'], isA<Map>());
    });

    // TC-111: resourceAction (static method reference)
    test('resourceAction', () {
      final action = MCPUIJsonGenerator.resourceAction(
        uri: 'data://temperature',
        binding: 'currentTemp',
      );

      expect(action['type'], equals('resource'));
      expect(action['uri'], equals('data://temperature'));
      expect(action['binding'], equals('currentTemp'));
    });

    // TC-112: batchAction (static method reference)
    test('batchAction', () {
      final action = MCPUIJsonGenerator.batchAction(
        actions: [
          MCPUIJsonGenerator.stateAction(
            action: 'set',
            path: 'loading',
            value: true,
          ),
          MCPUIJsonGenerator.toolAction('loadData'),
        ],
      );

      expect(action['type'], equals('batch'));
      expect(action['actions'], isA<List>());
      expect(action['actions'].length, equals(2));
    });

    // TC-113: conditionalAction (static method reference)
    test('conditionalAction', () {
      final action = MCPUIJsonGenerator.conditionalAction(
        condition: '{{isLoggedIn}}',
        then: MCPUIJsonGenerator.navigationAction(
          action: 'push',
          route: '/home',
        ),
        orElse: MCPUIJsonGenerator.navigationAction(
          action: 'push',
          route: '/login',
        ),
      );

      expect(action['type'], equals('conditional'));
      expect(action['condition'], equals('{{isLoggedIn}}'));
      expect(action['then'], isA<Map>());
      expect(action['else'], isA<Map>());
    });
  });
}
