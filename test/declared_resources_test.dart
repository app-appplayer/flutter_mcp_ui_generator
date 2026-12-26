import 'package:flutter_mcp_ui_generator/flutter_mcp_ui_generator.dart';
import 'package:test/test.dart';

/// Declared resources (spec 03 §3.5.6; 04 §4.5 `refresh`).
void main() {
  test('a declaration writes `uri` and only what was asked for', () {
    expect(MCPUIJsonGenerator.declaredResource(uri: 'ui://config'),
        {'uri': 'ui://config'});
    final onUpdate = MCPUIJsonGenerator.toolAction('seen');
    expect(
        MCPUIJsonGenerator.declaredResource(
            uri: 'ui://sensors/t', subscribe: true, onUpdate: onUpdate),
        {'uri': 'ui://sensors/t', 'subscribe': true, 'onUpdate': onUpdate});
  });

  test('`refreshResource` names the declaration', () {
    expect(MCPUIJsonGenerator.refreshResource('config'),
        {'type': 'resource', 'action': 'refresh', 'name': 'config'});
  });

  test('an application carries its declarations', () {
    final app = MCPUIBuilder.application(title: 'T', version: '1.0.0')
        .initialRoute('/home')
        .addRoute('/home', 'ui://pages/home')
        .resources({
      'live': MCPUIJsonGenerator.declaredResource(
          uri: 'ui://live', subscribe: true),
    }).build();
    expect(app['resources'], {
      'live': {'uri': 'ui://live', 'subscribe': true},
    });
  });

  test('a page carries its declarations', () {
    final page = MCPUIBuilder.page(title: 'T').resources({
      'config': MCPUIJsonGenerator.declaredResource(uri: 'ui://config'),
    }).content(MCPUIJsonGenerator.text('{{resources.config.value}}')).build();
    expect(page['resources'], {
      'config': {'uri': 'ui://config'},
    });
  });
}
