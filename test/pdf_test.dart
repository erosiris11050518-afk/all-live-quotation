import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:all_live_quotation/data/catalog.dart';
import 'package:all_live_quotation/models/quote.dart';
import 'package:all_live_quotation/services/quote_pdf.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'generate actual CJK PDF examples for all price levels and long notes',
    () async {
      final catalog = await Catalog.load();
      final dir = Directory('build/pdf-verification')
        ..createSync(recursive: true);
      for (final p in catalog.plans) {
        final q = catalog
            .draft(p)
            .copyWith(
              client: '客户展示样稿',
              project: '现场声音技术合作',
              internalNotes: 'SECRET_INTERNAL_NEVER_EXPORT',
              assessment: 'SECRET_ASSESSMENT_NEVER_EXPORT',
              payment: '按双方确认的阶段及付款节点执行。',
              publicNotes: '现场施工条件、交付范围与验收标准由双方书面确认。',
              discounts: [
                const Discount('SECRET_PENDING_NEVER_EXPORT', cents: 100000),
                Discount('案例合作', cents: 80000, confirmed: p.id == 'B'),
              ],
            );
        final bytes = await QuotePdf.create(q, sample: true);
        expect(bytes.take(5).toList(), [37, 80, 68, 70, 45]);
        await File('${dir.path}/plan-${p.id}.pdf').writeAsBytes(bytes);
      }
      final large = catalog
          .draft(catalog.plans.last)
          .copyWith(
            client: '分页测试',
            project: '长文案',
            services: List.generate(
              80,
              (i) => ServiceItem('第 ${i + 1} 项服务：设备选型、施工协调、测量分析与交付确认。'),
            ),
            publicNotes: List.filled(100, '双方确认服务范围与实施安排。').join(),
          );
      await File('${dir.path}/multipage.pdf')
          .writeAsBytes(await QuotePdf.create(large));
    },
    timeout: const Timeout(Duration(minutes: 2)),
  );
}
