import 'package:flutter/material.dart';

import '../data/catalog.dart';
import '../data/quote_store.dart';
import '../models/quote.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'pdf_screen.dart';

class QuoteEditor extends StatefulWidget {
  const QuoteEditor({
    super.key,
    required this.quote,
    required this.store,
    required this.catalog,
  });
  final Quote quote;
  final QuoteStore store;
  final Catalog catalog;
  @override
  State<QuoteEditor> createState() => _QuoteEditorState();
}

class _QuoteEditorState extends State<QuoteEditor> {
  final form = GlobalKey<FormState>();
  late Quote quote = widget.quote;
  late final fields = <String, TextEditingController>{
    'client': TextEditingController(text: quote.client),
    'project': TextEditingController(text: quote.project),
    'contact': TextEditingController(text: quote.contact),
    'notes': TextEditingController(text: quote.publicNotes),
    'internal': TextEditingController(text: quote.internalNotes),
    'payment': TextEditingController(text: quote.payment),
    'validity': TextEditingController(text: quote.validUntil),
    'assessment': TextEditingController(text: quote.assessment),
    'price': TextEditingController(text: moneyInput(quote.baseCents)),
  };
  bool dirty = false, busy = false;
  @override
  void dispose() {
    for (final c in fields.values) {
      c.dispose();
    }
    super.dispose();
  }

  void change(Quote next) => setState(() {
    quote = next;
    dirty = true;
  });
  Quote? collect() {
    if (!form.currentState!.validate()) return null;
    final q = quote.copyWith(
      client: fields['client']!.text.trim(),
      project: fields['project']!.text.trim(),
      contact: fields['contact']!.text.trim(),
      publicNotes: fields['notes']!.text.trim(),
      internalNotes: fields['internal']!.text,
      payment: fields['payment']!.text.trim(),
      validUntil: fields['validity']!.text.trim(),
      assessment: fields['assessment']!.text.trim(),
      baseCents: parseMoney(fields['price']!.text),
    );
    final error = q.validate();
    if (error != null) {
      showMessage(context, error);
      return null;
    }
    return q;
  }

  Future<void> save({bool copy = false}) async {
    final q = collect();
    if (q == null || busy) return;
    setState(() => busy = true);
    try {
      final saved = await widget.store.save(
        copy
            ? q.copyWith(id: newId(), revision: 0, createdAt: DateTime.now())
            : q,
      );
      if (!mounted) return;
      setState(() {
        quote = saved;
        dirty = false;
      });
      showMessage(context, copy ? '已另存为新报价' : '已保存到本机');
    } catch (e) {
      if (mounted) showMessage(context, '保存未完成：$e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> back() async {
    if (busy) return;
    if (dirty &&
        !await confirm(
          context,
          '还有未保存的修改',
          '离开会丢弃本次尚未保存的修改。',
          action: '放弃并离开',
        )) {
      return;
    }
    if (!mounted) return;
    setState(() => dirty = false);
    Navigator.pop(context, quote.revision > 0);
  }

  Future<void> preview() async {
    final q = collect();
    if (q == null) return;
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) =>
            QuotePdfScreen(quote: q.copyWith(updatedAt: DateTime.now())),
      ),
    );
  }

  Future<void> editService([int? index]) async {
    final c = TextEditingController(
      text: index == null ? '' : quote.services[index].title,
    );
    final value = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(index == null ? '新增服务' : '修改服务'),
        content: TextField(
          controller: c,
          autofocus: true,
          maxLength: 300,
          minLines: 1,
          maxLines: 3,
          decoration: const InputDecoration(labelText: '服务内容'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () {
              if (c.text.trim().isNotEmpty) {
                Navigator.pop(context, c.text.trim());
              }
            },
            child: const Text('确认'),
          ),
        ],
      ),
    );
    // The dialog transition may still render its field after the route returns.
    await Future<void>.delayed(const Duration(milliseconds: 250));
    c.dispose();
    if (!mounted || value == null) return;
    final items = [...quote.services];
    if (index == null) {
      if (items.length >= 80) {
        showMessage(context, '最多支持 80 项服务');
        return;
      }
      items.add(ServiceItem(value));
    } else {
      items[index] = ServiceItem(value, included: items[index].included);
    }
    change(
      quote.copyWith(
        services: items,
        scopeChanged: true,
        priceConfirmed: false,
      ),
    );
  }

  Widget field(
    String id,
    String label, {
    int lines = 1,
    bool required = false,
    int limit = 150,
  }) => TextFormField(
    controller: fields[id],
    maxLength: limit,
    minLines: lines,
    maxLines: lines == 1 ? 1 : lines + 3,
    decoration: InputDecoration(labelText: label, counterText: ''),
    validator: (value) => required && (value == null || value.trim().isEmpty)
        ? '请填写$label'
        : null,
    onChanged: (_) {
      if (!dirty) setState(() => dirty = true);
    },
  );
  Widget section(String title, List<Widget> children) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Surface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 20),
          ...children,
        ],
      ),
    ),
  );
  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !dirty && !busy,
    onPopInvokedWithResult: (popped, result) {
      if (!popped) back();
    },
    child: Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: back,
          tooltip: '返回',
          icon: const Icon(Icons.arrow_back),
        ),
        title: Text(quote.revision == 0 ? '新建报价' : '编辑报价'),
        actions: [
          IconButton(
            onPressed: busy ? null : preview,
            tooltip: '预览 PDF',
            icon: const Icon(Icons.picture_as_pdf_outlined),
          ),
          PopupMenuButton<String>(
            onSelected: (v) {
              if (v == 'copy') save(copy: true);
            },
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'copy', child: Text('另存为新报价')),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton(
              onPressed: busy ? null : save,
              child: Text(busy ? '保存中' : '保存'),
            ),
          ),
        ],
      ),
      body: Form(
        key: form,
        child: SingleChildScrollView(
          child: WideContent(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PageTitle(quote.planName, '修改服务与价格后，保存为客户专属报价。'),
                section('客户与项目', [
                  field('client', '客户名称', required: true, limit: 100),
                  const SizedBox(height: 14),
                  field('project', '项目名称', required: true),
                  const SizedBox(height: 14),
                  field('contact', '联系人 / 联系方式'),
                  const SizedBox(height: 14),
                  field('validity', '报价有效期至', limit: 100),
                ]),
                section('服务范围', [
                  ...quote.services.asMap().entries.map(
                    (e) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Checkbox(
                            value: e.value.included,
                            onChanged: (v) {
                              final items = [...quote.services];
                              items[e.key] = ServiceItem(
                                e.value.title,
                                included: v!,
                              );
                              change(
                                quote.copyWith(
                                  services: items,
                                  scopeChanged: true,
                                  priceConfirmed: false,
                                ),
                              );
                            },
                          ),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Text(e.value.title),
                            ),
                          ),
                          IconButton(
                            tooltip: '修改服务',
                            onPressed: () => editService(e.key),
                            icon: const Icon(Icons.edit_outlined, size: 19),
                          ),
                          IconButton(
                            tooltip: '删除服务',
                            onPressed: () {
                              final items = [...quote.services]
                                ..removeAt(e.key);
                              change(
                                quote.copyWith(
                                  services: items,
                                  scopeChanged: true,
                                  priceConfirmed: false,
                                ),
                              );
                            },
                            icon: const Icon(Icons.close, size: 19),
                          ),
                        ],
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: editService,
                    icon: const Icon(Icons.add),
                    label: const Text('增加服务项目'),
                  ),
                ]),
                section('价格与合作优惠', [
                  TextFormField(
                    controller: fields['price'],
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(labelText: '服务报价（元）'),
                    validator: (v) {
                      try {
                        parseMoney(v ?? '');
                        return null;
                      } on FormatException catch (e) {
                        return e.message;
                      }
                    },
                    onChanged: (v) {
                      try {
                        change(quote.copyWith(baseCents: parseMoney(v)));
                      } on FormatException {
                        if (!dirty) setState(() => dirty = true);
                      }
                    },
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('显示为起步价'),
                    subtitle: const Text('用于尚需评估范围的定制服务'),
                    value: quote.starting,
                    onChanged: (v) => change(quote.copyWith(starting: v)),
                  ),
                  if (quote.scopeChanged)
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('已确认调整后的服务范围及总价'),
                      value: quote.priceConfirmed,
                      onChanged: (v) =>
                          change(quote.copyWith(priceConfirmed: v!)),
                    ),
                  const Divider(),
                  const Text('仅勾选“已确认”的金额计入客户报价。'),
                  const SizedBox(height: 14),
                  ...quote.discounts.asMap().entries.map(
                    (e) => Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final input = TextFormField(
                            key: ValueKey('discount-${e.key}'),
                            initialValue: moneyInput(e.value.cents),
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: InputDecoration(
                              labelText: '${e.value.title}（元）',
                            ),
                            validator: (v) {
                              try {
                                parseMoney(v ?? '');
                                return null;
                              } on FormatException catch (err) {
                                return err.message;
                              }
                            },
                            onChanged: (v) {
                              try {
                                final list = [...quote.discounts];
                                list[e.key] = Discount(
                                  e.value.title,
                                  cents: parseMoney(v),
                                  confirmed: e.value.confirmed,
                                );
                                change(quote.copyWith(discounts: list));
                              } on FormatException {
                                if (!dirty) setState(() => dirty = true);
                              }
                            },
                          );
                          final toggle = CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('已确认'),
                            value: e.value.confirmed,
                            onChanged: (v) {
                              final list = [...quote.discounts];
                              list[e.key] = Discount(
                                e.value.title,
                                cents: e.value.cents,
                                confirmed: v!,
                              );
                              change(quote.copyWith(discounts: list));
                            },
                          );
                          return constraints.maxWidth < 450
                              ? Column(children: [input, toggle])
                              : Row(
                                  children: [
                                    Expanded(child: input),
                                    const SizedBox(width: 16),
                                    SizedBox(width: 135, child: toggle),
                                  ],
                                );
                        },
                      ),
                    ),
                  ),
                  const Divider(),
                  Wrap(
                    spacing: 18,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      const Text('当前报价'),
                      Text(
                        quote.priceLabel,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      if (quote.discountCents > quote.baseCents)
                        const Text(
                          '优惠超过报价，请修改',
                          style: TextStyle(color: Colors.red),
                        ),
                    ],
                  ),
                ]),
                section('对外合作说明', [
                  field('payment', '付款约定', lines: 2, limit: 4000),
                  const SizedBox(height: 14),
                  field(
                    'notes',
                    '交付、验收及其他约定（显示在 PDF 中）',
                    lines: 3,
                    limit: 4000,
                  ),
                  if (quote.planId == 'D')
                    const Padding(
                      padding: EdgeInsets.only(top: 15),
                      child: Text(
                        '设计及全程技术跟进服务费；设备、材料及施工另报。',
                        style: TextStyle(color: AppColors.muted),
                      ),
                    ),
                ]),
                section('项目跟进 · 仅工作台可见', [
                  DropdownButtonFormField<int>(
                    initialValue: quote.stage,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: '当前阶段'),
                    items: widget.catalog
                        .strings('stages')
                        .asMap()
                        .entries
                        .map(
                          (e) => DropdownMenuItem(
                            value: e.key,
                            child: Text(e.value),
                          ),
                        )
                        .toList(),
                    onChanged: (v) => change(quote.copyWith(stage: v)),
                  ),
                  const SizedBox(height: 14),
                  field('assessment', '评估记录', lines: 3, limit: 4000),
                  const SizedBox(height: 14),
                  field(
                    'internal',
                    '内部谈判备注（不进入展示和 PDF）',
                    lines: 3,
                    limit: 4000,
                  ),
                ]),
                const Padding(
                  padding: EdgeInsets.only(bottom: 32),
                  child: Text(
                    '报价保存在当前设备。可在“我的报价”中导出备份，迁移到其他设备。',
                    style: TextStyle(color: AppColors.muted),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
