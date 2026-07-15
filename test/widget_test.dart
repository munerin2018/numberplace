// 画面が表示されることを確認する簡単なテストです。

import 'package:flutter_test/flutter_test.dart';

import 'package:numberplace/main.dart';

void main() {
  testWidgets('タイトルと数字パッドが表示される', (WidgetTester tester) async {
    await tester.pumpWidget(const NumberPlaceApp());
    await tester.pump();

    expect(find.text('ナンプレ'), findsOneWidget);
    expect(find.text('1'), findsOneWidget); // 数字パッドの1
    expect(find.text('9'), findsOneWidget);
  });
}
