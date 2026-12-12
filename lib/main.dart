import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'data/catalog.dart';
import 'data/quote_store.dart';
import 'models/quote.dart';
import 'screens/editor_screen.dart';
import 'screens/library_screen.dart';
import 'screens/showcase.dart';
import 'theme.dart';
import 'widgets/common.dart';

const publicShowcase = bool.fromEnvironment(
  'PUBLIC_SHOWCASE',
  defaultValue: true,
);
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AllLiveApp());
}

class AllLiveApp extends StatelessWidget {
  const AllLiveApp({
    super.key,
    this.catalog,
    this.store,
    this.showcase = publicShowcase,
  });
  final Catalog? catalog;
  final QuoteStore? store;
  final bool showcase;
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'ALL LIVE · 让现场更好',
    debugShowCheckedModeBanner: false,
    theme: appTheme(),
    locale: const Locale('zh', 'CN'),
    supportedLocales: const [Locale('zh', 'CN'), Locale('en')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: catalog != null
        ? MainShell(catalog: catalog!, store: store, showcase: showcase)
        : Bootstrap(showcase: showcase),
  );
}

class Bootstrap extends StatefulWidget {
  const Bootstrap({super.key, required this.showcase});
  final bool showcase;
  @override
  State<Bootstrap> createState() => _BootstrapState();
}

class _BootstrapState extends State<Bootstrap> {
  late Future<(Catalog, QuoteStore?)> loaded = load();
  Future<(Catalog, QuoteStore?)> load() async =>
      (await Catalog.load(), widget.showcase ? null : await QuoteStore.open());
  @override
  Widget build(BuildContext context) => FutureBuilder<(Catalog, QuoteStore?)>(
    future: loaded,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.showcase ? '内容暂时未能加载' : '本机报价库暂时无法打开',
                    style: const TextStyle(fontSize: 22),
                  ),
                  const SizedBox(height: 15),
                  Text(
                    widget.showcase
                        ? '请稍后重试，继续了解我们的服务与合作方案。'
                        : '请确认浏览器允许本地存储，或设备有可用存储空间。原有报价不会被重置。',
                  ),
                  const SizedBox(height: 10),
                  if (!widget.showcase) Text('${snapshot.error}', maxLines: 4),
                  const SizedBox(height: 22),
                  FilledButton(
                    onPressed: () => setState(() => loaded = load()),
                    child: const Text('重试'),
                  ),
                ],
              ),
            ),
          ),
        );
      }
      if (!snapshot.hasData) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      return MainShell(
        catalog: snapshot.data!.$1,
        store: snapshot.data!.$2,
        showcase: widget.showcase,
      );
    },
  );
}

class MainShell extends StatefulWidget {
  const MainShell({
    super.key,
    required this.catalog,
    required this.store,
    required this.showcase,
  });
  final Catalog catalog;
  final QuoteStore? store;
  final bool showcase;
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int page = 0, libraryVersion = 0;
  bool presenting = false;
  Map<String, int> prices = {};
  final scroll = ScrollController();
  bool get customerOnly => widget.showcase || presenting;
  @override
  void initState() {
    super.initState();
    loadPrices();
  }

  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  Future<void> loadPrices() async {
    try {
      final values = await widget.store?.prices() ?? <String, int>{};
      if (mounted) setState(() => prices = values);
    } catch (e) {
      if (mounted) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) showMessage(context, '默认价格读取失败：$e');
        });
      }
    }
  }

  void navigate(int index) {
    setState(() => page = index);
    if (scroll.hasClients) scroll.jumpTo(0);
  }

  Future<void> create(Plan plan) async {
    if (widget.store == null) return;
    await Navigator.push(
      context,
      MaterialPageRoute<bool>(
        builder: (_) => QuoteEditor(
          quote: widget.catalog.draft(plan, price: prices[plan.id]),
          store: widget.store!,
          catalog: widget.catalog,
        ),
      ),
    );
    if (mounted) setState(() => libraryVersion++);
  }

  Future<void> settings() async {
    final controllers = {
      for (final p in widget.catalog.plans)
        p.id: TextEditingController(
          text: moneyInput(prices[p.id] ?? p.priceCents),
        ),
    };
    final form = GlobalKey<FormState>();
    final result = await showDialog<Map<String, int>>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('默认方案价格'),
        content: SizedBox(
          width: 400,
          child: Form(
            key: form,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('仅影响之后新建的报价，已保存的客户报价保持原价。'),
                  const SizedBox(height: 18),
                  ...widget.catalog.plans.map(
                    (p) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: TextFormField(
                        controller: controllers[p.id],
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(labelText: '${p.name}（元）'),
                        validator: (s) {
                          try {
                            parseMoney(s ?? '');
                            return null;
                          } on FormatException catch (e) {
                            return e.message;
                          }
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () {
              if (form.currentState!.validate()) {
                Navigator.pop(
                  context,
                  controllers.map((k, v) => MapEntry(k, parseMoney(v.text))),
                );
              }
            },
            child: const Text('保存'),
          ),
        ],
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 250));
    for (final c in controllers.values) {
      c.dispose();
    }
    if (result == null || !mounted) return;
    try {
      await widget.store!.setPrices(result);
      if (mounted) setState(() => prices = result);
    } catch (e) {
      if (mounted) showMessage(context, '默认价格保存失败：$e');
    }
  }

  Widget nav() => Wrap(
    spacing: 5,
    runSpacing: 5,
    children: [
      for (final entry in [
        customerOnly ? '现场体验' : '合作方式',
        customerOnly ? '服务方案' : '标准报价',
        customerOnly ? '共创项目' : '标杆合作',
        if (!customerOnly) '我的报价',
      ].asMap().entries)
        TextButton(
          style: TextButton.styleFrom(
            foregroundColor: page == entry.key
                ? AppColors.ink
                : AppColors.onDark,
            backgroundColor: page == entry.key
                ? AppColors.selected
                : Colors.transparent,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 15),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(11),
            ),
          ),
          onPressed: () => navigate(entry.key),
          child: Text(entry.value),
        ),
    ],
  );
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          ColoredBox(
            color: AppColors.charcoal,
            child: WideContent(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: LayoutBuilder(
                  builder: (context, box) {
                    final logo = Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: AppColors.apricot,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Image.asset(
                            'assets/images/logo.png',
                            width: 52,
                            height: 38,
                            semanticLabel: 'ALL LIVE 标志',
                          ),
                        ),
                        const SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.catalog.text('brand'),
                              style: const TextStyle(
                                color: AppColors.onDark,
                                fontSize: 21,
                                letterSpacing: 2,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              widget.catalog.text('tagline'),
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.mutedOnDark,
                              ),
                            ),
                          ],
                        ),
                      ],
                    );
                    final controls = !widget.showcase
                        ? PopupMenuButton<String>(
                            tooltip: '工作台与展示',
                            onSelected: (v) {
                              if (v == 'mode') {
                                setState(() {
                                  presenting = !presenting;
                                  if (presenting && page == 3) page = 0;
                                });
                              } else {
                                settings();
                              }
                            },
                            itemBuilder: (_) => [
                              PopupMenuItem(
                                value: 'mode',
                                child: Text(presenting ? '返回工作台' : '进入客户展示'),
                              ),
                              if (!presenting)
                                const PopupMenuItem(
                                  value: 'settings',
                                  child: Text('默认方案价格'),
                                ),
                            ],
                            icon: Icon(
                              presenting
                                  ? Icons.visibility_outlined
                                  : Icons.tune,
                              color: AppColors.onDark,
                            ),
                          )
                        : const SizedBox.shrink();
                    return box.maxWidth >= 850
                        ? Row(children: [logo, const Spacer(), nav(), controls])
                        : Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [logo, controls],
                              ),
                              const SizedBox(height: 13),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: nav(),
                              ),
                            ],
                          );
                  },
                ),
              ),
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: SingleChildScrollView(
              controller: scroll,
              child: WideContent(
                child: Padding(
                  padding: const EdgeInsets.only(top: 22, bottom: 30),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (page == 0)
                        HomePage(catalog: widget.catalog, onNavigate: navigate),
                      if (page == 1)
                        QuotePage(
                          catalog: widget.catalog,
                          prices: prices,
                          onCreate: customerOnly ? null : create,
                        ),
                      if (page == 2)
                        SignaturePage(
                          catalog: widget.catalog,
                          onAssess: customerOnly
                              ? null
                              : () => create(
                                  widget.catalog.plans.firstWhere(
                                    (p) => p.id == 'D',
                                  ),
                                ),
                        ),
                      if (page == 3 && !customerOnly)
                        QuoteLibrary(
                          key: ValueKey(libraryVersion),
                          store: widget.store!,
                          catalog: widget.catalog,
                        ),
                      const SizedBox(height: 36),
                      const Divider(),
                      const SizedBox(height: 18),
                      const Text(
                        'ALL LIVE · 让一切，生动起来。',
                        style: TextStyle(color: AppColors.muted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
