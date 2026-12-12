import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:sembast/sembast_memory.dart';
import 'package:all_live_quotation/data/catalog.dart';
import 'package:all_live_quotation/data/quote_store.dart';
import 'package:all_live_quotation/models/quote.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Catalog catalog;
  late QuoteStore store;
  setUp(() async {
    catalog = await Catalog.load();
    store = QuoteStore(await databaseFactoryMemory.openDatabase(newId()));
  });
  tearDown(() => store.db.close());
  Quote draft() => catalog
      .draft(catalog.plans[1])
      .copyWith(client: '测试场地', project: '演出系统优化');
  test('money uses exact cents and rejects invalid numbers', () {
    expect(parseMoney('0.29'), 29);
    expect(parseMoney('6800.01'), 680001);
    expect(money(680001), '¥6,800.01');
    for (final s in ['-1', 'NaN', '1.001', '100000000', '']) {
      expect(() => parseMoney(s), throwsFormatException);
    }
  });
  test('only confirmed discounts count and over-discount is invalid', () {
    final q = draft().copyWith(
      discounts: [
        const Discount('未确认', cents: 200000),
        const Discount('案例', cents: 80000, confirmed: true),
      ],
    );
    expect(q.totalCents, 600000);
    expect(q.validate(), isNull);
    expect(
      q
          .copyWith(
            discounts: [const Discount('错误', cents: 9999999, confirmed: true)],
          )
          .validate(),
      isNotNull,
    );
  });
  test('3D scope in B C D and full design price', () {
    for (final id in ['B', 'C', 'D']) {
      expect(
        catalog.plans
            .firstWhere((p) => p.id == id)
            .items
            .any((s) => s.contains('3D')),
        isTrue,
      );
    }
    expect(catalog.plans.firstWhere((p) => p.id == 'D').priceCents, 3000000);
  });
  test(
    'save reload revise preserves original creation and rejects stale writes',
    () async {
      final one = await store.save(draft());
      expect(one.revision, 1);
      final loaded = (await store.all()).single;
      expect(loaded.toJson(), one.toJson());
      final two = await store.save(loaded.copyWith(project: '已修改项目'));
      expect(two.revision, 2);
      expect(two.createdAt, one.createdAt);
      await expectLater(
        store.save(one.copyWith(project: '旧窗口')),
        throwsA(isA<RevisionConflict>()),
      );
      expect((await store.all()).single.project, '已修改项目');
      await expectLater(store.delete(one), throwsA(isA<RevisionConflict>()));
    },
  );
  test(
    'backup roundtrip never overwrites and invalid import is atomic',
    () async {
      final saved = await store.save(draft().copyWith(internalNotes: '仅内部可见'));
      final backup = await store.backup();
      expect(await store.importBackup(backup), 1);
      final rows = await store.all();
      expect(rows.length, 2);
      expect(rows.map((q) => q.id).toSet().length, 2);
      expect(rows.every((q) => q.internalNotes == '仅内部可见'), isTrue);
      final bad = {
        'format': 'all-live-quotes',
        'version': 1,
        'quotes': [
          saved.toJson(),
          {'id': 'broken'},
        ],
      };
      await expectLater(store.importBackup(jsonEncode(bad)), throwsA(anything));
      expect((await store.all()).length, 2);
    },
  );
  test('editing defaults does not rewrite saved customer prices', () async {
    await store.save(draft());
    await store.setPrices({'B': 990000});
    expect((await store.all()).single.baseCents, 680000);
    expect((await store.prices())['B'], 990000);
  });
  test(
    'invalid persisted shape fails instead of discarding existing records',
    () {
      final invalid = draft().toJson()..['baseCents'] = -1;
      expect(() => Quote.fromJson(invalid), throwsFormatException);
    },
  );
}
