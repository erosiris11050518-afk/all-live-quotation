import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sembast/sembast_memory.dart';
import 'package:all_live_quotation/data/catalog.dart';
import 'package:all_live_quotation/data/quote_store.dart';
import 'package:all_live_quotation/main.dart';
import 'package:all_live_quotation/models/quote.dart';
import 'package:all_live_quotation/screens/showcase.dart';
import 'package:all_live_quotation/theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Catalog loadedCatalog;
  setUpAll(() async {
    loadedCatalog = await Catalog.load();
  });
  testWidgets('customer build has no library, editor or settings', (
    tester,
  ) async {
    final c = loadedCatalog;
    await tester.pumpWidget(AllLiveApp(catalog: c));
    await tester.pumpAndSettle();
    expect(find.text('我的报价'), findsNothing);
    expect(find.byTooltip('工作台与展示'), findsNothing);
    await tester.tap(find.text('服务方案'));
    await tester.pumpAndSettle();
    expect(find.text('定制客户报价'), findsNothing);
    expect(find.text('查看 PDF 样稿'), findsNothing);
    expect(find.text('查看服务方案 PDF'), findsOneWidget);
    expect(find.text(c.plans[1].audience), findsOneWidget);
    await tester.tap(find.text('共创项目'));
    await tester.pumpAndSettle();
    final assessment = find.text('了解项目评估');
    await tester.ensureVisible(assessment);
    await tester.tap(assessment);
    await tester.pumpAndSettle();
    expect(find.text('一起，从了解场地开始。'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('mobile pages and full-design choice do not overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final c = loadedCatalog;
    await tester.pumpWidget(AllLiveApp(catalog: c, showcase: true));
    await tester.pumpAndSettle();
    for (final label in ['服务方案', '共创项目', '现场体验']) {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
    await tester.tap(find.text('服务方案'));
    await tester.pumpAndSettle();
    final fullDesign = find.text(c.plans.last.name).first;
    await tester.ensureVisible(fullDesign);
    await tester.tap(fullDesign);
    await tester.pumpAndSettle();
    expect(find.text('比较其他方案'), findsOneWidget);
    expect(find.text(c.plans.last.intro), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'customer presentation excludes internal notes and pending discount',
    (tester) async {
      final c = loadedCatalog;
      final q = c
          .draft(c.plans[1])
          .copyWith(
            client: '测试客户',
            project: '测试项目',
            internalNotes: 'SECRET_INTERNAL',
            assessment: 'SECRET_ASSESSMENT',
            discounts: [const Discount('SECRET_PENDING', cents: 1000)],
          );
      await tester.pumpWidget(
        MaterialApp(
          theme: appTheme(),
          home: CustomerQuoteScreen(quote: q),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('SECRET'), findsNothing);
      expect(find.text('测试客户'), findsWidgets);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('workbench exposes save workflow', (tester) async {
    final c = loadedCatalog;
    final db = (await tester.runAsync(
      () => databaseFactoryMemory.openDatabase('widget-${newId()}'),
    ))!;
    addTearDown(db.close);
    await tester.pumpWidget(
      AllLiveApp(catalog: c, store: QuoteStore(db), showcase: false),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('我的报价'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('新建报价'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, '客户名称'), '测试客户');
    await tester.enterText(find.widgetWithText(TextFormField, '项目名称'), '测试项目');
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();
    final saved = await tester.runAsync(() => QuoteStore(db).all());
    expect(saved!.single.client, '测试客户');
    expect(tester.takeException(), isNull);
  });
}
