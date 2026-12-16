import 'dart:ui' show Size;
import 'package:material_ui/material_ui.dart' show Icons, EditableText, TextInputAction;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cing_app/main.dart';
import 'package:cing_app/router.dart';

Future<void> boot(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390 * 2, 844 * 2);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  router.go('/login');
  await tester.pumpWidget(const ProviderScope(child: CingApp()));
  await tester.pumpAndSettle();
  await tester.tap(find.text('登入').first);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('登入後進入房源管理，有待驗收橫幅', (tester) async {
    await boot(tester);
    expect(find.text('房源管理'), findsOneWidget);
    expect(find.text('東京A房'), findsOneWidget);
    expect(find.text('1 筆清潔待驗收'), findsOneWidget);
  });

  testWidgets('房源搜尋即時過濾', (tester) async {
    await boot(tester);
    await tester.enterText(find.byType(EditableText).first, '新宿');
    await tester.pumpAndSettle();
    expect(find.text('東京B房'), findsOneWidget);
    expect(find.text('東京A房'), findsNothing);
    await tester.enterText(find.byType(EditableText).first, 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('找不到「zzz」'), findsOneWidget);
  });

  testWidgets('驗收：全部通過才能結案，結案後移到已完成', (tester) async {
    await boot(tester);
    tester.view.physicalSize = const Size(390 * 2, 1700 * 2); // 4 區卡片需要較高視窗
    await tester.tap(find.text('1 筆清潔待驗收'));
    await tester.pumpAndSettle();
    expect(find.text('還有 4 區待驗'), findsOneWidget);
    for (var i = 0; i < 4; i++) {
      await tester.tap(find.text('通過').at(i));
      await tester.pumpAndSettle();
    }
    expect(find.text('確認結案'), findsOneWidget);
    await tester.tap(find.text('確認結案'));
    await tester.pumpAndSettle();
    expect(find.text('驗收通過 · 已結案'), findsOneWidget);
    await tester.tap(find.text('好的'));
    await tester.pumpAndSettle();
    expect(find.text('訂房管理'), findsOneWidget);
    expect(find.text('清潔已驗收'), findsOneWidget);
  });

  testWidgets('驗收：任一區退回 → 不可結案，只能退回重做', (tester) async {
    await boot(tester);
    await tester.tap(find.text('1 筆清潔待驗收'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('退回').first);
    await tester.pumpAndSettle();
    expect(find.text('確認結案'), findsNothing);
    expect(find.text('退回重做（1 區）'), findsOneWidget);
    await tester.tap(find.text('退回重做（1 區）'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('確認退回'));
    await tester.pumpAndSettle();
    expect(find.text('退回重做'), findsOneWidget); // 清潔中分頁的狀態標籤
  });

  testWidgets('訂房詳情 → 變更房門密碼', (tester) async {
    await boot(tester);
    await tester.tap(find.text('訂房').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('詳情').first);
    await tester.pumpAndSettle();
    expect(find.text('654321'), findsOneWidget);
    await tester.tap(find.text('變更'));
    await tester.pumpAndSettle();
    for (final k in '123456'.split('')) {
      await tester.tap(find.text(k));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.pumpAndSettle();
    expect(find.text('變更成功'), findsOneWidget);
    await tester.tap(find.text('好的'));
    await tester.pumpAndSettle();
    expect(find.text('123456'), findsOneWidget);
  });

  testWidgets('訊息：已完成對話唯讀、進行中可傳訊', (tester) async {
    await boot(tester);
    await tester.tap(find.text('訊息').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('已完成').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('張先生'));
    await tester.pumpAndSettle();
    expect(find.text('對話已結束，此訂單已完成、無法回覆'), findsOneWidget);
    expect(find.text('輸入訊息'), findsNothing);
    router.pop();
    await tester.pumpAndSettle();
    await tester.tap(find.text('進行中').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Leonardo D.'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), '測試訊息');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump(const Duration(milliseconds: 1000));
    await tester.pumpAndSettle();
    expect(find.text('測試訊息'), findsOneWidget);
    expect(find.text('收到，謝謝您！'), findsOneWidget);
  });

  testWidgets('新增訂房：驗證必填', (tester) async {
    await boot(tester);
    await tester.tap(find.byIcon(Icons.add_rounded).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('確定新增'));
    await tester.pumpAndSettle();
    expect(find.text('請選擇房源'), findsOneWidget);
    expect(find.text('請輸入姓名'), findsOneWidget);
    expect(find.text('請選擇入住日'), findsOneWidget);
  });
}
