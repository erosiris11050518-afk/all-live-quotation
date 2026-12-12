import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:printing/printing.dart';

import '../models/quote.dart';
import '../services/quote_pdf.dart';
import '../widgets/common.dart';

class QuotePdfScreen extends StatefulWidget {
  const QuotePdfScreen({super.key, required this.quote, this.sample = false});
  final Quote quote;
  final bool sample;
  @override
  State<QuotePdfScreen> createState() => _QuotePdfScreenState();
}

class _QuotePdfScreenState extends State<QuotePdfScreen> {
  late final bytes = QuotePdf.create(widget.quote, sample: widget.sample);
  bool busy = false;
  Future<void> save() async {
    setState(() => busy = true);
    try {
      final result = await FilePicker.saveFile(
        fileName: widget.quote.filename,
        bytes: await bytes,
        mimeType: 'application/pdf',
      );
      if (mounted && result != null) showMessage(context, 'PDF 已导出');
    } catch (e) {
      if (mounted) showMessage(context, '导出未完成：$e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.sample ? 'ALL LIVE · 服务方案' : 'ALL LIVE · 专属报价'),
      actions: [
        TextButton.icon(
          onPressed: busy ? null : save,
          icon: const Icon(Icons.download_outlined),
          label: Text(busy ? '正在导出' : '保存 PDF'),
        ),
        const SizedBox(width: 12),
      ],
    ),
    body: PdfPreview(
      build: (_) => bytes,
      pdfFileName: widget.quote.filename,
      canChangePageFormat: false,
      canChangeOrientation: false,
      allowPrinting: true,
      allowSharing: true,
      canDebug: false,
      onError: (context, error) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text('无法生成 PDF：$error'),
        ),
      ),
    ),
  );
}
