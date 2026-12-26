import 'package:flutter_mcp_ui_generator/flutter_mcp_ui_generator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('withCancellation marks a group a cancel may end', () {
    final group = MCPUIJsonGenerator.sequenceAction(actions: const []);
    expect(MCPUIJsonGenerator.withCancellation(group), {
      ...group,
      'cancellable': true,
    });
    expect(
        MCPUIJsonGenerator.withCancellation(group,
            id: 'x', onCancel: const {'type': 'state'}),
        {
          ...group,
          'cancellable': true,
          'id': 'x',
          'onCancel': {'type': 'state'},
        });
  });
}
