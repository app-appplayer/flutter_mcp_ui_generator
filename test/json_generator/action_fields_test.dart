import 'package:flutter_mcp_ui_core/flutter_mcp_ui_core.dart'
    show ActionSpecRegistry;
import 'package:flutter_mcp_ui_generator/flutter_mcp_ui_generator.dart';
import 'package:test/test.dart';

typedef _G = MCPUIJsonGenerator;

void main() {
  final next = _G.submitAction();

  /// Every action builder with every field it can write.
  final built = <String, Map<String, dynamic>>{
    'tool': _G.toolAction('save',
        params: {'a': 1},
        onSuccess: next,
        onError: next,
        id: 'run',
        bindResult: 'result',
        timeoutMs: 0,
        onTimeout: next,
        cancellable: true,
        onCancel: next,
        loading: {'binding': 'busy'}),
    'state': _G.stateAction(
        action: 'removeAt', binding: 'items', index: 2, value: 1, amount: 1),
    'navigation': _G.navigationAction(
        action: 'push',
        route: '/a',
        params: {'id': 1},
        index: '{{i}}',
        transition: {'style': 'fade'},
        url: 'https://example.com',
        target: 'same'),
    'resource': _G.resourceAction(
        uri: 'ui://a',
        binding: 'a',
        autoUnsubscribe: true,
        onSubscriptionError: next,
        onSuccess: next,
        onError: next),
    'batch':
        _G.batchAction(actions: [next], sequential: false, stopOnError: true),
    'parallel': _G.parallelAction(
        actions: [next], onAllComplete: next, onAnyError: next),
    'sequence': _G.sequenceAction(
        actions: [next], stopOnError: false, onComplete: next),
    'conditional':
        _G.conditionalAction(condition: '{{a}}', then: next, orElse: next),
    'cancel': _G.cancelAction(actionId: 'run'),
    'notification': _G.notificationAction(
        message: 'Saved',
        severity: 'success',
        durationMs: 1000,
        position: 'top',
        action: {'label': 'Undo', 'onTap': next}),
    'animation': _G.animationAction(
        target: 'card',
        property: 'opacity',
        from: 0,
        to: 1,
        durationMs: 200,
        curve: 'standard',
        delayMs: 50,
        repeat: 'infinite',
        reverse: true,
        onComplete: next),
    'ready-made animation':
        _G.animationAction(target: 'card', animation: 'fadeIn'),
    'dialog':
        _G.dialogAction(dialog: {'type': 'alertDialog'}, onDismiss: next),
    'submit': next,
    'event': _G.eventAction(event: 'a', data: 1),
    'payment': _G.paymentAction(
        itemId: 'a', seller: 's', amount: 1, onSuccess: next, onError: next),
    'location': _G.locationAction(
        precision: 'fine', onSuccess: next, onError: next),
    'permission':
        _G.permissionAction(permissions: ['file.read'], onComplete: next),
    'identity':
        _G.identityAction(action: 'promote', onSuccess: next, onError: next),
    'sound': _G.soundPlayAction(
        source: 'bundle://a.mp3', id: 'a', volume: 1, loop: true, onError: next),
    'sound stop': _G.soundStopAction(id: 'a'),
    'media': _G.mediaSeekAction(id: 'a', position: 3),
  };

  group('what a builder writes is what the action registry declares', () {
    built.forEach((name, action) {
      test(name, () {
        final read = ActionSpecRegistry.validateAction(action);
        for (final entry in action.entries) {
          expect(read, containsPair(entry.key, entry.value));
        }
      });
    });
  });
}
