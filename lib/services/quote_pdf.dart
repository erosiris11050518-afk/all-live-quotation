import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/quote.dart';

class QuotePdf {
  static Future<Uint8List> create(Quote quote, {bool sample = false}) async {
    final error = quote.validate(requireClient: !sample);
    if (error != null) throw FormatException(error);
    final font = pw.Font.ttf(
      await rootBundle.load('assets/fonts/NotoSansSC-Regular.ttf'),
    );
    final logo = pw.MemoryImage(
      (await rootBundle.load('assets/images/logo.png')).buffer.asUint8List(),
    );
    final ink = PdfColor.fromHex('#302D28'),
        muted = PdfColor.fromHex('#756858'),
        line = PdfColor.fromHex('#DAD0C2'),
        orange = PdfColor.fromHex('#FF852F');
    final doc = pw.Document(
      title: sample
          ? 'ALL LIVE · ${quote.planName}'
          : '${quote.client} · ${quote.planName}',
      author: 'ALL LIVE',
      subject: '现场声音技术服务报价',
    );
    pw.Widget text(String value, {double size = 10, PdfColor? color}) =>
        pw.Text(
          value,
          style: pw.TextStyle(
            fontSize: size,
            color: color ?? ink,
            lineSpacing: 2,
          ),
        );
    pw.Widget info(String a, String b) => pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 4),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(width: 64, child: text(a, color: muted)),
          pw.Expanded(child: text(b.isEmpty ? '待确认' : b)),
        ],
      ),
    );
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(42, 38, 42, 36),
        theme: pw.ThemeData.withFont(base: font, bold: font),
        maxPages: 30,
        header: (context) => pw.Container(
          margin: const pw.EdgeInsets.only(bottom: 18),
          padding: const pw.EdgeInsets.only(bottom: 14),
          decoration: pw.BoxDecoration(
            border: pw.Border(bottom: pw.BorderSide(color: orange, width: 2)),
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Row(
                children: [
                  pw.Image(logo, width: 42, height: 30),
                  pw.SizedBox(width: 10),
                  text('ALL LIVE', size: 19),
                ],
              ),
              text(sample ? '技术服务方案' : '技术服务报价单', size: 9, color: muted),
            ],
          ),
        ),
        footer: (context) => pw.Container(
          padding: const pw.EdgeInsets.only(top: 12),
          decoration: pw.BoxDecoration(
            border: pw.Border(top: pw.BorderSide(color: line)),
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              text(
                sample
                    ? 'ALL LIVE · 服务方案 ${quote.planId}'
                    : '${quote.number} · 修订 ${quote.revision}',
                size: 8,
                color: muted,
              ),
              text(
                'ALL LIVE · ${context.pageNumber} / ${context.pagesCount}',
                size: 8,
                color: muted,
              ),
            ],
          ),
        ),
        build: (context) => [
          text(quote.planName, size: 22),
          pw.SizedBox(height: 12),
          if (quote.planId == 'D')
            text('面向新建场地与既有系统重塑，从前期规划到演出交付，全程统筹声学空间与系统设计。', color: muted),
          pw.SizedBox(height: 16),
          if (!sample) ...[
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Expanded(
                  child: pw.Column(
                    children: [
                      info('客户', quote.client),
                      info('项目', quote.project),
                    ],
                  ),
                ),
                pw.SizedBox(width: 20),
                pw.Expanded(
                  child: pw.Column(
                    children: [
                      info('报价日期', dateLabel(quote.updatedAt)),
                      info('有效期至', quote.validUntil),
                    ],
                  ),
                ),
              ],
            ),
            if (quote.contact.isNotEmpty) info('联系人', quote.contact),
          ],
          pw.SizedBox(height: 14),
          ...quote.services
              .where((s) => s.included)
              .toList()
              .asMap()
              .entries
              .map(
                (entry) => pw.Container(
                  padding: const pw.EdgeInsets.symmetric(vertical: 4.5),
                  decoration: pw.BoxDecoration(
                    border: pw.Border(
                      top: pw.BorderSide(color: line, width: .5),
                    ),
                  ),
                  child: pw.Row(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.SizedBox(
                        width: 27,
                        child: text(
                          '${entry.key + 1}'.padLeft(2, '0'),
                          size: 9,
                          color: muted,
                        ),
                      ),
                      pw.Expanded(child: text(entry.value.title)),
                    ],
                  ),
                ),
              ),
          pw.SizedBox(height: 20),
          if (quote.discountCents > 0) ...[
            info('原报价', money(quote.baseCents)),
            ...quote.discounts
                .where((d) => d.confirmed && d.cents > 0)
                .map((d) => info(d.title, '- ${money(d.cents)}')),
          ],
          pw.Container(
            padding: const pw.EdgeInsets.all(14),
            decoration: pw.BoxDecoration(
              color: PdfColor.fromHex('#F5D3B0'),
              borderRadius: pw.BorderRadius.circular(10),
            ),
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                pw.Expanded(
                  child: text(
                    quote.pricePending
                        ? '范围已调整 · 价格待确认'
                        : quote.planId == 'D'
                        ? '设计及全程技术跟进服务费'
                        : '方案服务费',
                    size: 11,
                  ),
                ),
                pw.SizedBox(width: 15),
                text(quote.priceLabel, size: 25),
              ],
            ),
          ),
          pw.SizedBox(height: 17),
          if (quote.planId == 'D')
            text(
              '设备、材料及施工费用另报。服务费按场地规模、项目复杂度、设计深度及现场跟进安排确定。',
              size: 9,
              color: muted,
            ),
          if (quote.services.any((s) => s.included && s.title.contains('3D')))
            text('3D 声学模拟的工作范围、模型资料与成果形式按场地条件确认。', size: 9, color: muted),
          if (quote.pricePending)
            text('服务范围已调整，以上金额仅供协商；需重新确认成交价格。', size: 9, color: muted),
          pw.SizedBox(height: 12),
          if (!sample) info('付款约定', quote.payment),
          if (quote.publicNotes.isNotEmpty) ...[
            text('合作说明', size: 12),
            pw.SizedBox(height: 6),
            text(quote.publicNotes),
          ],
          if (sample)
            text(
              '服务与费用供沟通参考。确认场地条件、服务范围及实施安排后，我们将为你提供专属报价。',
              size: 9,
              color: muted,
            ),
        ],
      ),
    );
    return doc.save();
  }
}
