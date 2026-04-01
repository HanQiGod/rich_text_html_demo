import 'package:flutter_test/flutter_test.dart';

import 'package:rich_text_html_demo/main.dart';

void main() {
  testWidgets('renders rich text demo shell', (WidgetTester tester) async {
    await tester.pumpWidget(const RichFlowApp());

    expect(find.text('富文本流转实验室'), findsOneWidget);
    expect(find.text('原生富文本'), findsOneWidget);
    expect(find.text('编辑导出'), findsOneWidget);
    expect(find.text('HTML 预览'), findsOneWidget);
  });
}
