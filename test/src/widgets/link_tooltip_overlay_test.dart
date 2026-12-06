@TestOn('browser')
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:html_editor_enhanced/html_editor.dart';
import 'package:html_editor_enhanced/src/widgets/link_tooltip_overlay.dart';
import 'package:web/web.dart' as web;

BoxDecoration _tooltipDecoration(WidgetTester tester) {
  final container = tester.widget<Container>(
    find.ancestor(
      of: find.text('https://example.org'),
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is Container &&
            widget.decoration is BoxDecoration &&
            (widget.decoration as BoxDecoration).border != null,
      ),
    ).first,
  );
  return container.decoration as BoxDecoration;
}

Future<LinkTooltipOverlay> _showTooltip(
  WidgetTester tester,
  LinkTooltipOverlayOptions options,
) async {
  late BuildContext context;
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(body: Builder(builder: (ctx) {
      context = ctx;
      return const SizedBox.expand();
    })),
  ));
  final tooltip = LinkTooltipOverlay(tooltipOverlayOptions: options);
  tooltip.show(context, 'https://example.org', web.DOMRect(20, 20, 100, 20));
  await tester.pumpAndSettle();
  return tooltip;
}

void main() {
  testWidgets('SHOULD let a translucent background show the page', (tester) async {
    final tooltip = await _showTooltip(
      tester,
      const LinkTooltipOverlayOptions(backgroundColor: Colors.transparent),
    );

    final material = tester.widget<Material>(
      find.ancestor(of: find.text('https://example.org'), matching: find.byType(Material)).first,
    );
    expect(material.type, MaterialType.transparency);
    tooltip.hide();
  });

  testWidgets('should keep the white panel when no colours are given', (tester) async {
    final tooltip = await _showTooltip(tester, const LinkTooltipOverlayOptions());

    final decoration = _tooltipDecoration(tester);
    expect(decoration.color, Colors.white);
    expect((decoration.border as Border).top.color, const Color(0xFFE6E1E5));
    tooltip.hide();
  });

  testWidgets('should paint the panel with the given colours', (tester) async {
    const background = Color(0xFF1C1C1E);
    const border = Color(0xFF3A3A3C);
    final tooltip = await _showTooltip(
      tester,
      const LinkTooltipOverlayOptions(backgroundColor: background, borderColor: border),
    );

    final decoration = _tooltipDecoration(tester);
    expect(decoration.color, background);
    expect((decoration.border as Border).top.color, border);
    tooltip.hide();
  });
}
