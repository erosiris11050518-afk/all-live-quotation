import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../data/catalog.dart';
import '../data/quote_store.dart';
import '../models/quote.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'editor_screen.dart';
import 'showcase.dart';

class QuoteLibrary extends StatefulWidget {
  const QuoteLibrary({super.key, required this.store, required this.catalog});
  final QuoteStore store;
  final Catalog catalog;
  @override
  State<QuoteLibrary> createState() => _QuoteLibraryState();
}

class _QuoteLibraryState extends State<QuoteLibrary> {
  late Future<List<Quote>> quotes = widget.store.all();
  String query = '';
  bool busy = false;
  void reload() => setState(() => quotes = widget.store.all());
  Future<void> edit(Quote q, {bool copy = false}) async {
    await Navigator.push(
      context,
      MaterialPageRoute<bool>(
        builder: (_) => QuoteEditor(
          quote: copy
              ? q.copyWith(
                  id: newId(),
                  revision: 0,
                  createdAt: DateTime.now(),
                  updatedAt: DateTime.now(),
                )
              : q,
          store: widget.store,
          catalog: widget.catalog,
        ),
      ),
    );
    if (mounted) reload();
  }

  Future<void> backup() async {
    setState(() => busy = true);
    try {
      final bytes = Uint8List.fromList(
        utf8.encode(await widget.store.backup()),
      );
      final result = await FilePicker.saveFile(
        fileName: 'ALL-LIVE-工作台备份-${dateLabel(DateTime.now())}.json',
        bytes: bytes,
        mimeType: 'application/json',
      );
      if (mounted && result != null) showMessage(context, '备份已导出，包含内部备注，请自行保管');
    } catch (e) {
      if (mounted) showMessage(context, '备份未完成：$e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> restore() async {
    setState(() => busy = true);
    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );
      if (file == null) return;
      final length = await file.length();
      if (length != null && length > 10 * 1024 * 1024) {
        throw const FormatException('备份不能超过 10 MB');
      }
      final bytes = await file.readAsBytes();
      if (bytes.length > 10 * 1024 * 1024) {
        throw const FormatException('备份不能超过 10 MB');
      }
      final count = await widget.store.importBackup(utf8.decode(bytes));
      if (mounted) {
        reload();
        showMessage(context, '已导入 $count 份报价副本，原报价保持不变');
      }
    } catch (e) {
      if (mounted) showMessage(context, '无法导入，原有数据未改动：$e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> remove(Quote q) async {
    if (!await confirm(
      context,
      '删除这份报价？',
      '${q.client} · ${q.project}\n删除后需通过已有备份恢复。',
      action: '删除',
    )) {
      return;
    }
    try {
      await widget.store.delete(q);
      if (mounted) reload();
    } catch (e) {
      if (mounted) showMessage(context, '删除未完成：$e');
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const PageTitle('我的报价', '保存在当前设备。需要换设备时，可导出并导入工作台备份。'),
      Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          FilledButton.icon(
            onPressed: busy
                ? null
                : () async {
                    final plan = widget.catalog.plans.firstWhere(
                      (p) => p.id == 'B',
                    );
                    final prices = await widget.store.prices();
                    if (mounted) {
                      edit(widget.catalog.draft(plan, price: prices['B']));
                    }
                  },
            icon: const Icon(Icons.add),
            label: const Text('新建报价'),
          ),
          OutlinedButton.icon(
            onPressed: busy ? null : backup,
            icon: const Icon(Icons.download_outlined),
            label: const Text('导出工作台备份'),
          ),
          OutlinedButton.icon(
            onPressed: busy ? null : restore,
            icon: const Icon(Icons.upload_file_outlined),
            label: const Text('导入备份'),
          ),
        ],
      ),
      const SizedBox(height: 22),
      TextField(
        decoration: const InputDecoration(
          prefixIcon: Icon(Icons.search),
          labelText: '搜索客户或项目',
        ),
        onChanged: (value) =>
            setState(() => query = value.trim().toLowerCase()),
      ),
      const SizedBox(height: 22),
      FutureBuilder<List<Quote>>(
        future: quotes,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Surface(
              child: Column(
                children: [
                  Text('读取未完成：${snapshot.error}'),
                  const SizedBox(height: 12),
                  OutlinedButton(onPressed: reload, child: const Text('重试')),
                ],
              ),
            );
          }
          if (!snapshot.hasData) {
            return const Padding(
              padding: EdgeInsets.all(40),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          final filtered = snapshot.data!
              .where(
                (q) => '${q.client} ${q.project}'.toLowerCase().contains(query),
              )
              .toList();
          if (filtered.isEmpty) {
            return const Surface(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text('还没有符合条件的报价。选择一个方案，创建第一份客户报价。'),
              ),
            );
          }
          return Column(
            children: filtered
                .map(
                  (q) => Padding(
                    padding: const EdgeInsets.only(bottom: 15),
                    child: Surface(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      q.project,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium,
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      q.client,
                                      style: const TextStyle(
                                        color: AppColors.muted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              PopupMenuButton<String>(
                                onSelected: (v) {
                                  if (v == 'copy') edit(q, copy: true);
                                  if (v == 'delete') remove(q);
                                },
                                itemBuilder: (_) => [
                                  const PopupMenuItem(
                                    value: 'copy',
                                    child: Text('复制为新报价'),
                                  ),
                                  const PopupMenuItem(
                                    value: 'delete',
                                    child: Text('删除'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 15),
                          Text(q.planName),
                          const SizedBox(height: 8),
                          Text(
                            q.priceLabel,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 13),
                          Text(
                            '${widget.catalog.strings('stages')[q.stage]} · ${dateLabel(q.updatedAt)} · 修订 ${q.revision}',
                            style: const TextStyle(
                              color: AppColors.muted,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 18),
                          Wrap(
                            spacing: 12,
                            runSpacing: 10,
                            children: [
                              FilledButton.icon(
                                onPressed: () => edit(q),
                                icon: const Icon(Icons.edit_outlined, size: 18),
                                label: const Text('修改报价'),
                              ),
                              OutlinedButton.icon(
                                onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute<void>(
                                    builder: (_) =>
                                        CustomerQuoteScreen(quote: q),
                                  ),
                                ),
                                icon: const Icon(
                                  Icons.visibility_outlined,
                                  size: 18,
                                ),
                                label: const Text('客户展示'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                )
                .toList(),
          );
        },
      ),
    ],
  );
}
