import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rich_text_html_demo/src/demo_document.dart';

void main() {
  test('exportSegmentsToHtml maps styles and link tags', () {
    final html = exportSegmentsToHtml(const <DemoSegment>[
      DemoSegment(
        text: 'Hello',
        tone: DemoTone.coral,
        bold: true,
        italic: true,
        underline: true,
        href: 'https://example.com',
      ),
    ]);

    expect(
      html,
      '<p><a href="https://example.com"><strong><em><u><span style="color:#c2410c;">Hello</span></u></em></strong></a></p>',
    );
  });

  test('textSpanToHtml keeps inline styles and widget fallback', () {
    const baseStyle = TextStyle(color: Color(0xFF18212F), fontSize: 18);

    final html = textSpanToHtml(
      TextSpan(
        style: baseStyle,
        children: <InlineSpan>[
          const TextSpan(
            text: 'Bold',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          const WidgetSpan(child: SizedBox(width: 8, height: 8)),
        ],
      ),
    );

    expect(html, contains('font-size:18px'));
    expect(html, contains('font-weight:bold'));
    expect(html, contains('[Widget]'));
  });

  test('parseSupportedHtml rebuilds styled text spans', () {
    final spans = parseSupportedHtml(
      '<p><strong>Hello</strong><br/><a href="https://example.com"><span style="color:#0f766e;">World</span></a></p>',
    );

    final textSpans = spans.whereType<TextSpan>().toList();
    expect(textSpans.map((TextSpan span) => span.text).join(), 'Hello\nWorld');
    expect(textSpans.first.style?.fontWeight, FontWeight.w700);
    expect(textSpans.last.style?.color, const Color(0xFF0F766E));
    expect(textSpans.last.style?.decoration, TextDecoration.underline);
  });
}
