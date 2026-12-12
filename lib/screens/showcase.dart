import 'package:flutter/material.dart';

import '../data/catalog.dart';
import '../models/quote.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'pdf_screen.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.catalog, required this.onNavigate});
  final Catalog catalog;
  final ValueChanged<int> onNavigate;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                'assets/images/stage.jpg',
                fit: BoxFit.cover,
                alignment: Alignment.centerRight,
                excludeFromSemantics: true,
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF211208).withValues(alpha: .86),
                      const Color(0xFF211208).withValues(alpha: .15),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(
                MediaQuery.sizeOf(context).width < 600 ? 27 : 42,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '现场声音 · 技术合作',
                    style: TextStyle(
                      color: Color(0xFFFFCFA5),
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    catalog.text('heroTitle'),
                    style: TextStyle(
                      fontSize: MediaQuery.sizeOf(context).width < 600
                          ? 34
                          : 46,
                      fontWeight: FontWeight.w600,
                      height: 1.3,
                      color: const Color(0xFFFFF2DF),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    catalog.text('heroCopy'),
                    style: const TextStyle(
                      color: Color(0xFFFFDFC1),
                      height: 1.9,
                    ),
                  ),
                  const SizedBox(height: 28),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      FilledButton.icon(
                        onPressed: () => onNavigate(1),
                        icon: const Icon(Icons.arrow_forward, size: 18),
                        label: const Text('找到适合你的方案'),
                      ),
                      TextButton(
                        onPressed: () => onNavigate(2),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.onDark,
                        ),
                        child: const Text('一起探索场地的可能'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      '现场氛围参考',
                      style: TextStyle(color: Color(0xFFD1B59C), fontSize: 10),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 36),
      Text(
        catalog.text('experienceTitle'),
        style: Theme.of(context).textTheme.titleLarge,
      ),
      const SizedBox(height: 10),
      Text(
        catalog.text('experienceIntro'),
        style: const TextStyle(color: AppColors.muted),
      ),
      const SizedBox(height: 22),
      LayoutBuilder(
        builder: (context, box) {
          final columns = box.maxWidth >= 850
              ? 3
              : box.maxWidth >= 550
              ? 2
              : 1;
          final icons = [
            Icons.graphic_eq,
            Icons.surround_sound_outlined,
            Icons.spatial_audio_off_outlined,
            Icons.headphones_outlined,
            Icons.mic_none,
            Icons.handshake_outlined,
          ];
          return Wrap(
            spacing: 14,
            runSpacing: 14,
            children: [
              for (final e in catalog.strings('goals').asMap().entries)
                SizedBox(
                  width: (box.maxWidth - (columns - 1) * 14) / columns,
                  child: Surface(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(icons[e.key], color: const Color(0xFFAC480B)),
                        const SizedBox(height: 14),
                        Text(
                          e.value,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          catalog.strings('goalDescriptions')[e.key],
                          style: const TextStyle(color: AppColors.muted),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
      const SizedBox(height: 36),
      Text(
        catalog.text('welcomeTitle'),
        style: Theme.of(context).textTheme.titleLarge,
      ),
      const SizedBox(height: 15),
      Text(
        catalog.text('welcomeCopy'),
        style: const TextStyle(color: AppColors.muted, height: 1.9),
      ),
      const SizedBox(height: 28),
      LayoutBuilder(
        builder: (context, box) {
          Widget choice(
            int page,
            IconData icon,
            String title,
            String subtitle,
            String copy,
          ) => SizedBox(
            width: box.maxWidth >= 700 ? (box.maxWidth - 18) / 2 : box.maxWidth,
            child: Surface(
              onTap: () => onNavigate(page),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon, size: 30, color: const Color(0xFFB15C20)),
                  const SizedBox(height: 20),
                  Text(title, style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(copy),
                  const SizedBox(height: 22),
                  const Divider(),
                  const SizedBox(height: 8),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('查看方案'),
                      Icon(Icons.arrow_forward, size: 19),
                    ],
                  ),
                ],
              ),
            ),
          );
          return Wrap(
            spacing: 18,
            runSpacing: 18,
            children: [
              choice(
                1,
                Icons.assignment_outlined,
                '标准服务报价',
                'Standard Service',
                '明确、高效、灵活的专业技术服务。\n从适合当下的方案，开启合作。',
              ),
              choice(
                2,
                Icons.graphic_eq,
                '标杆项目合作',
                'Signature Project',
                '先探索潜力，再定义成果。\n一起发现这个场地最好的可能性。',
              ),
            ],
          );
        },
      ),
    ],
  );
}

class QuotePage extends StatefulWidget {
  const QuotePage({
    super.key,
    required this.catalog,
    required this.prices,
    this.onCreate,
  });
  final Catalog catalog;
  final Map<String, int> prices;
  final ValueChanged<Plan>? onCreate;
  @override
  State<QuotePage> createState() => _QuotePageState();
}

class _QuotePageState extends State<QuotePage> {
  String selected = 'B';
  final plansKey = GlobalKey();
  final detailsKey = GlobalKey();

  void choose(String id) {
    setState(() => selected = id);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && detailsKey.currentContext != null) {
        Scrollable.ensureVisible(
          detailsKey.currentContext!,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final plan = widget.catalog.plans.firstWhere((p) => p.id == selected);
    final quote = widget.catalog.draft(plan, price: widget.prices[plan.id]);
    Widget selectCard(Plan p, {bool full = false}) => Semantics(
      selected: p.id == selected,
      button: true,
      label:
          '${p.name}，${money(widget.prices[p.id] ?? p.priceCents)}${p.starting ? '起' : ''}',
      child: Surface(
        selected: p.id == selected,
        color: full ? AppColors.charcoal : null,
        onTap: () => choose(p.id),
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  full ? '新建场地与系统重塑' : '方案 ${p.id}',
                  style: TextStyle(
                    color: full ? AppColors.mutedOnDark : AppColors.muted,
                    fontSize: 12,
                  ),
                ),
                if (p.id == 'B')
                  const Text(
                    '推荐',
                    style: TextStyle(fontSize: 11, color: Color(0xFFA34C13)),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              p.name,
              style: TextStyle(
                color: full ? AppColors.onDark : AppColors.ink,
                fontSize: full ? 21 : 17,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              p.audience,
              style: TextStyle(
                color: full ? AppColors.mutedOnDark : AppColors.muted,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              '${money(widget.prices[p.id] ?? p.priceCents)}${p.starting ? ' 起' : ''}',
              style: TextStyle(
                color: full ? AppColors.selected : AppColors.ink,
                fontSize: full ? 29 : 27,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Text(
                  p.id == selected ? '正在了解此方案' : '查看服务内容',
                  style: TextStyle(
                    color: full ? AppColors.selected : AppColors.ink,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  p.id == selected ? Icons.check : Icons.arrow_downward,
                  size: 15,
                  color: full ? AppColors.selected : AppColors.ink,
                ),
              ],
            ),
            if (full) ...[
              const SizedBox(height: 10),
              const Text(
                '建筑声学 · 电路与布线规划 · 定制机柜与吊挂 · 音响设计 · 3D 声学模拟',
                style: TextStyle(color: AppColors.mutedOnDark, fontSize: 13),
              ),
              const SizedBox(height: 8),
              const Text(
                '设计及全程技术跟进服务；设备、材料及施工另报。',
                style: TextStyle(color: AppColors.mutedOnDark, fontSize: 12),
              ),
            ],
          ],
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PageTitle(
          widget.catalog.text('quoteTitle'),
          widget.catalog.text('quoteIntro'),
        ),
        Text(
          widget.catalog.text('quoteFlexible'),
          style: const TextStyle(color: AppColors.muted, height: 1.9),
        ),
        const SizedBox(height: 28),
        LayoutBuilder(
          key: plansKey,
          builder: (context, box) => Wrap(
            spacing: 14,
            runSpacing: 14,
            children: widget.catalog.plans
                .where((p) => p.id != 'D')
                .map(
                  (p) => SizedBox(
                    width: box.maxWidth >= 720
                        ? (box.maxWidth - 28) / 3
                        : box.maxWidth,
                    child: selectCard(p),
                  ),
                )
                .toList(),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: selectCard(
            widget.catalog.plans.firstWhere((p) => p.id == 'D'),
            full: true,
          ),
        ),
        const SizedBox(height: 30),
        LayoutBuilder(
          key: detailsKey,
          builder: (context, box) {
            final details = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextButton.icon(
                  onPressed: () => Scrollable.ensureVisible(
                    plansKey.currentContext!,
                    duration: const Duration(milliseconds: 350),
                    curve: Curves.easeOutCubic,
                  ),
                  icon: const Icon(Icons.arrow_upward, size: 16),
                  label: const Text('比较其他方案'),
                ),
                const SizedBox(height: 12),
                Text(plan.name, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 10),
                Text(
                  plan.intro,
                  style: const TextStyle(color: AppColors.muted),
                ),
                const SizedBox(height: 18),
                ...plan.items.map(
                  (s) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 3),
                          child: Icon(
                            Icons.check,
                            size: 18,
                            color: Color(0xFFAB521A),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(child: Text(s)),
                      ],
                    ),
                  ),
                ),
              ],
            );
            final summary = QuoteSummary(
              quote: quote,
              sample: true,
              onEdit: widget.onCreate == null
                  ? null
                  : () => widget.onCreate!(plan),
            );
            return box.maxWidth >= 850
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: details),
                      const SizedBox(width: 28),
                      SizedBox(width: 290, child: summary),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [details, const SizedBox(height: 24), summary],
                  );
          },
        ),
        const SizedBox(height: 28),
        const Divider(),
        ExpansionTile(
          tilePadding: EdgeInsets.zero,
          title: Text(
            widget.catalog.text('partnerTitle'),
            style: const TextStyle(fontSize: 16),
          ),
          childrenPadding: const EdgeInsets.only(bottom: 20),
          children: [
            Text(
              widget.catalog.text('partnerCopy'),
              style: const TextStyle(color: AppColors.muted, height: 1.9),
            ),
            const SizedBox(height: 15),
            Wrap(
              spacing: 18,
              runSpacing: 10,
              children: widget.catalog
                  .strings('discounts')
                  .map((d) => Text(d))
                  .toList(),
            ),
            const SizedBox(height: 12),
            const Text(
              '具体合作条件与优惠金额，双方确认后列入正式报价。',
              style: TextStyle(color: AppColors.muted, fontSize: 12),
            ),
          ],
        ),
      ],
    );
  }
}

class QuoteSummary extends StatelessWidget {
  const QuoteSummary({
    super.key,
    required this.quote,
    this.sample = false,
    this.onEdit,
  });
  final Quote quote;
  final bool sample;
  final VoidCallback? onEdit;
  @override
  Widget build(BuildContext context) => Surface(
    color: AppColors.apricot,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          sample ? '从这里开启合作' : quote.client,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Text(
          sample ? '先了解服务，再一起确认适合你的安排。' : quote.project,
          style: const TextStyle(color: AppColors.muted, fontSize: 13),
        ),
        const SizedBox(height: 22),
        const Divider(),
        const SizedBox(height: 18),
        Text(
          quote.pricePending
              ? '服务范围已调整 · 价格待确认'
              : quote.starting
              ? '预估服务费'
              : sample
              ? '服务参考价'
              : '服务报价',
          style: const TextStyle(color: AppColors.muted, fontSize: 12),
        ),
        const SizedBox(height: 7),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            quote.priceLabel,
            style: const TextStyle(fontSize: 35, fontWeight: FontWeight.w500),
          ),
        ),
        if (quote.discountCents > 0) ...[
          const SizedBox(height: 8),
          Text(
            '已确认优惠 ${money(quote.discountCents)}',
            style: const TextStyle(color: AppColors.muted),
          ),
        ],
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) => QuotePdfScreen(quote: quote, sample: sample),
            ),
          ),
          icon: const Icon(Icons.picture_as_pdf_outlined, size: 19),
          label: Text(sample ? '查看服务方案 PDF' : '下载专属报价单'),
        ),
        if (onEdit != null) ...[
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: onEdit,
            icon: const Icon(Icons.edit_outlined, size: 18),
            label: const Text('定制客户报价'),
          ),
        ],
        const SizedBox(height: 17),
        Text(
          quote.planId == 'D'
              ? '设计及全程技术跟进服务费，设备、材料及施工另报。'
              : '具体服务范围与实施安排，以双方确认为准。',
          style: const TextStyle(fontSize: 12, color: AppColors.muted),
        ),
      ],
    ),
  );
}

class SignaturePage extends StatelessWidget {
  const SignaturePage({super.key, required this.catalog, this.onAssess});
  final Catalog catalog;
  final VoidCallback? onAssess;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      PageTitle(catalog.text('signatureTitle'), catalog.text('signatureIntro')),
      ...catalog.modules.asMap().entries.map(
        (e) => Padding(
          padding: const EdgeInsets.only(bottom: 13),
          child: Surface(
            padding: EdgeInsets.zero,
            child: ExpansionTile(
              initiallyExpanded: e.key == 0,
              tilePadding: const EdgeInsets.symmetric(
                horizontal: 23,
                vertical: 14,
              ),
              leading: Text(
                '0${e.key + 1}',
                style: const TextStyle(color: AppColors.muted),
              ),
              title: Text(
                e.value['title'],
                style: Theme.of(context).textTheme.titleMedium,
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  e.value['subtitle'],
                  style: const TextStyle(color: AppColors.muted, fontSize: 13),
                ),
              ),
              childrenPadding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              children: [
                if (e.key == 0) ...[
                  for (final role in [
                    (Icons.mic_none, '我希望歌手', '能够放下对声音的顾虑，真正享受歌唱。'),
                    (
                      Icons.music_note_outlined,
                      '我希望乐手',
                      '能够清楚地听见自己与彼此，更自由地表达音乐。',
                    ),
                    (Icons.people_outline, '我希望观众', '不仅仅是听到声音，而是真正感受到音乐。'),
                    (
                      Icons.storefront_outlined,
                      '我希望场地方',
                      '拥有长期稳定运营，并为之感到骄傲的演出空间。',
                    ),
                  ])
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Row(
                        children: [
                          Icon(role.$1, color: AppColors.muted),
                          const SizedBox(width: 20),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  role.$2,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  role.$3,
                                  style: const TextStyle(
                                    color: AppColors.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                ] else
                  Text(
                    e.value['body'],
                    style: const TextStyle(color: AppColors.muted, height: 1.9),
                  ),
              ],
            ),
          ),
        ),
      ),
      const SizedBox(height: 24),
      Text('一步一步，把期待变成现场。', style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 20),
      ...catalog
          .strings('stages')
          .asMap()
          .entries
          .map(
            (e) => IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: 32,
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 13,
                          backgroundColor: AppColors.selected,
                          child: Text(
                            '${e.key + 1}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.ink,
                            ),
                          ),
                        ),
                        if (e.key != 5)
                          Expanded(
                            child: VerticalDivider(
                              color: AppColors.line,
                              width: 1,
                            ),
                          ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(
                        left: 14,
                        top: 2,
                        bottom: 26,
                      ),
                      child: Text(
                        e.value,
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      const SizedBox(height: 8),
      Text('不止于调试，更致力于创造。', style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 14),
      const Text('先确定我们能做到多好，再讨论价格。', style: TextStyle(color: AppColors.muted)),
      const SizedBox(height: 24),
      FilledButton.icon(
        onPressed:
            onAssess ??
            () => showDialog<void>(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('一起，从了解场地开始。'),
                content: const Text(
                  '你可以先与我们聊聊：\n\n• 场地大小、布局与现有设备\n• 常见的演出形式和人员配置\n• 目前最希望改善的问题\n• 期待的效果、时间与预算安排\n\n把这些信息提供给与你沟通的 ALL LIVE 团队，我们一起确定下一步的现场考察安排。',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('知道了'),
                  ),
                ],
              ),
            ),
        icon: const Icon(Icons.arrow_forward),
        label: Text(onAssess == null ? '了解项目评估' : '开启项目评估'),
      ),
    ],
  );
}

class CustomerQuoteScreen extends StatelessWidget {
  const CustomerQuoteScreen({super.key, required this.quote});
  final Quote quote;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('ALL LIVE · 合作方案')),
    body: SingleChildScrollView(
      child: WideContent(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PageTitle(quote.project, '${quote.client} · ${quote.planName}'),
            QuoteSummary(quote: quote),
            const SizedBox(height: 28),
            Text('约定服务范围', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 14),
            ...quote.services
                .where((s) => s.included)
                .map(
                  (s) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.check, size: 18),
                    title: Text(s.title),
                  ),
                ),
            if (quote.discountCents > 0) ...[
              const Divider(),
              ...quote.discounts
                  .where((d) => d.confirmed && d.cents > 0)
                  .map(
                    (d) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(d.title),
                      trailing: Text('- ${money(d.cents)}'),
                    ),
                  ),
            ],
            if (quote.publicNotes.isNotEmpty) ...[
              const SizedBox(height: 22),
              Text('合作说明', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              Text(quote.publicNotes),
            ],
            if (quote.payment.isNotEmpty) ...[
              const SizedBox(height: 18),
              Text('付款约定：${quote.payment}'),
            ],
            const SizedBox(height: 18),
            Text(
              '报价有效期：${quote.validUntil.isEmpty ? '待双方确认' : quote.validUntil}',
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    ),
  );
}
