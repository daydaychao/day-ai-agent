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
  cleanerTests();
  registerTests();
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

Future<void> bootCleaner(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390 * 2, 1700 * 2);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  router.go('/login');
  await tester.pumpWidget(const ProviderScope(child: CingApp()));
  await tester.pumpAndSettle();
  await tester.tap(find.text('清潔員').first);
  await tester.pumpAndSettle();
  await tester.tap(find.text('登入').first);
  await tester.pumpAndSettle();
}

void cleanerTests() {
  testWidgets('清潔員：登入進入清潔管理，開放案件有 4 筆', (tester) async {
    await bootCleaner(tester);
    expect(find.text('開放中房源'), findsOneWidget);
    expect(find.text('東京AA房'), findsOneWidget);
    expect(find.text('東京DD房'), findsOneWidget);
  });

  testWidgets('清潔員：接受訂單 → 進入預約 → 取消後回到開放', (tester) async {
    await bootCleaner(tester);
    await tester.tap(find.text('東京BB房'));
    await tester.pumpAndSettle();
    expect(find.text('這次收入'), findsOneWidget);
    await tester.tap(find.text('接受訂單'));
    await tester.pumpAndSettle();
    expect(find.text('您已預約成功'), findsOneWidget);
    await tester.tap(find.text('好的'));
    await tester.pumpAndSettle();
    expect(find.text('您的預約訂單'), findsOneWidget);
    expect(find.text('東京BB房'), findsOneWidget);
    await tester.tap(find.text('取消訂單').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('確定取消'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('開放').first);
    await tester.pumpAndSettle();
    expect(find.text('東京BB房'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2)); // 等 toast 計時器結束
  });

  testWidgets('清潔員：清潔清單需先拍照才能完成，全部完成才能提交', (tester) async {
    await bootCleaner(tester);
    await tester.tap(find.text('清潔中').first);
    await tester.pumpAndSettle();
    expect(find.text('被退回'), findsOneWidget);
    await tester.tap(find.text('開始清潔'));
    await tester.pumpAndSettle();
    expect(find.text('還有 4 項未完成'), findsOneWidget);
    // 未拍照直接標記 → 提示
    await tester.tap(find.text('標記清潔完畢').first);
    await tester.pump();
    expect(find.text('請先上傳清潔照片'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 3));
    for (var i = 0; i < 4; i++) {
      await tester.tap(find.byIcon(Icons.photo_camera_outlined).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('標記清潔完畢').first);
      await tester.pumpAndSettle();
    }
    expect(find.text('全數完成 · 提交房東驗收'), findsOneWidget);
    await tester.tap(find.text('全數完成 · 提交房東驗收'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('好的'));
    await tester.pumpAndSettle();
    expect(find.text('東京EE房'), findsOneWidget); // 已移到待驗收
    expect(find.textContaining('等房東驗收', findRichText: true), findsWidgets);
  });

  testWidgets('清潔員：被退回案件，已通過區域預設打勾，只需重做退回區', (tester) async {
    await bootCleaner(tester);
    await tester.tap(find.text('清潔中').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('重新清潔'));
    await tester.pumpAndSettle();
    expect(find.text('2/4 完成'), findsOneWidget);
    expect(find.text('還有 2 項未完成'), findsOneWidget);
    expect(find.textContaining('廁所轉角仍有水垢'), findsWidgets);
  });

  testWidgets('清潔員：訊息分頁可傳訊給房東', (tester) async {
    await bootCleaner(tester);
    await tester.tap(find.text('訊息').last);
    await tester.pumpAndSettle();
    expect(find.text('東京EE房 · 房東'), findsOneWidget);
    await tester.enterText(find.byType(EditableText), '我到了');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump(const Duration(milliseconds: 1000));
    await tester.pumpAndSettle();
    expect(find.text('我到了'), findsOneWidget);
  });
}

void registerTests() {
  Future<void> openRegister(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390 * 2, 1100 * 2);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    router.go('/login');
    await tester.pumpWidget(const ProviderScope(child: CingApp()));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('立即註冊', findRichText: true));
    await tester.pumpAndSettle();
  }

  testWidgets('註冊：必填驗證與密碼確認', (tester) async {
    await openRegister(tester);
    expect(find.text('註冊帳號'), findsOneWidget);
    await tester.tap(find.text('送出註冊'));
    await tester.pumpAndSettle();
    expect(find.text('請輸入姓名'), findsOneWidget);
    expect(find.text('請輸入正確的 Email'), findsOneWidget);
    final fields = find.byType(EditableText);
    await tester.enterText(fields.at(3), '123456');
    await tester.enterText(fields.at(4), '654321');
    await tester.tap(find.text('送出註冊'));
    await tester.pumpAndSettle();
    expect(find.text('兩次密碼不一致'), findsOneWidget);
  });

  testWidgets('註冊清潔員 → 進入審核中畫面 → 登出回登入頁', (tester) async {
    await openRegister(tester);
    await tester.tap(find.text('清潔員'));
    await tester.pumpAndSettle();
    final fields = find.byType(EditableText);
    await tester.enterText(fields.at(0), '王小美');
    await tester.enterText(fields.at(1), '0912345678');
    await tester.enterText(fields.at(2), 'mei@example.com');
    await tester.enterText(fields.at(3), '123456a');
    await tester.enterText(fields.at(4), '123456a');
    await tester.tap(find.text('我同意服務條款與隱私權政策'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('送出註冊'));
    await tester.pumpAndSettle();
    expect(find.text('資料審核中'), findsOneWidget);
    expect(find.textContaining('清潔員'), findsWidgets);
    await tester.tap(find.text('登出'));
    await tester.pumpAndSettle();
    expect(find.text('歡迎回來'), findsOneWidget);
  });
}
