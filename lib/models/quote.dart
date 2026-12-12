import 'dart:math';

int parseMoney(String value) {
  if (!RegExp(r'^\d{1,8}(\.\d{1,2})?$').hasMatch(value.trim())) {
    throw const FormatException('请输入 0 至 99,999,999.99 之间的金额，最多两位小数');
  }
  final parts = value.trim().split('.');
  return int.parse(parts[0]) * 100 +
      (parts.length == 1 ? 0 : int.parse(parts[1].padRight(2, '0')));
}

String money(int cents) {
  final whole = (cents ~/ 100).toString().replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+$)'),
    (m) => '${m[1]},',
  );
  return '¥$whole${cents % 100 == 0 ? '' : '.${(cents % 100).toString().padLeft(2, '0')}'}';
}

String moneyInput(int cents) =>
    (cents / 100).toStringAsFixed(cents % 100 == 0 ? 0 : 2);
String dateLabel(DateTime date) =>
    '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
String newId() {
  final r = Random.secure();
  return List.generate(
    16,
    (_) => r.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ).join();
}

class ServiceItem {
  const ServiceItem(this.title, {this.included = true});
  final String title;
  final bool included;
  Map<String, Object?> toJson() => {'title': title, 'included': included};
  factory ServiceItem.fromJson(Map<String, dynamic> json) =>
      ServiceItem(json['title'] as String, included: json['included'] as bool);
}

class Discount {
  const Discount(this.title, {this.cents = 0, this.confirmed = false});
  final String title;
  final int cents;
  final bool confirmed;
  Map<String, Object?> toJson() => {
    'title': title,
    'cents': cents,
    'confirmed': confirmed,
  };
  factory Discount.fromJson(Map<String, dynamic> j) => Discount(
    j['title'] as String,
    cents: j['cents'] as int,
    confirmed: j['confirmed'] as bool,
  );
}

class Quote {
  Quote({
    required this.id,
    required this.planId,
    required this.planName,
    required this.client,
    required this.project,
    required this.baseCents,
    required this.services,
    required this.discounts,
    required this.createdAt,
    required this.updatedAt,
    this.revision = 0,
    this.starting = false,
    this.contact = '',
    this.publicNotes = '',
    this.internalNotes = '',
    this.payment = '',
    this.validUntil = '',
    this.stage = 0,
    this.assessment = '',
    this.scopeChanged = false,
    this.priceConfirmed = true,
  });
  final String id,
      planId,
      planName,
      client,
      project,
      contact,
      publicNotes,
      internalNotes,
      payment,
      validUntil,
      assessment;
  final int baseCents, revision, stage;
  final bool starting, scopeChanged, priceConfirmed;
  final List<ServiceItem> services;
  final List<Discount> discounts;
  final DateTime createdAt, updatedAt;
  int get discountCents =>
      discounts.where((d) => d.confirmed).fold(0, (n, d) => n + d.cents);
  int get totalCents => baseCents - discountCents;
  String get number =>
      'AL-${dateLabel(createdAt).replaceAll('-', '')}-${id.substring(0, 6).toUpperCase()}';
  bool get pricePending => scopeChanged && !priceConfirmed;
  String get priceLabel => '${money(totalCents)}${starting ? ' 起' : ''}';
  String get filename => 'ALL-LIVE-$number.pdf';

  String? validate({bool requireClient = true}) {
    if (!RegExp(r'^[a-f0-9]{32}$').hasMatch(id)) return '报价标识无效';
    if (requireClient && (client.trim().isEmpty || project.trim().isEmpty)) {
      return '请填写客户名称和项目名称';
    }
    if (baseCents < 0 || baseCents > 9999999999) return '报价金额超出允许范围';
    if (discounts.length > 20 ||
        discounts.any(
          (d) =>
              d.cents < 0 ||
              d.cents > 9999999999 ||
              d.title.trim().isEmpty ||
              d.title.length > 100,
        )) {
      return '优惠设置无效';
    }
    if (discountCents > baseCents) return '已确认优惠不能超过服务报价';
    if (services.isEmpty ||
        services.length > 80 ||
        !services.any((s) => s.included)) {
      return '请选择至少一项服务，最多支持 80 项';
    }
    if (services.any((s) => s.title.trim().isEmpty || s.title.length > 300)) {
      return '服务名称不能为空，且不能超过 300 字';
    }
    if (stage < 0 || stage > 5 || revision < 0) return '项目状态无效';
    if (client.length > 100 ||
        project.length > 150 ||
        contact.length > 150 ||
        planName.length > 150 ||
        planId.length > 40) {
      return '客户或项目字段过长';
    }
    if ([
      publicNotes,
      internalNotes,
      payment,
      assessment,
    ].any((s) => s.length > 4000)) {
      return '说明文字不能超过 4,000 字';
    }
    if (validUntil.length > 100) return '有效期字段过长';
    return null;
  }

  Quote copyWith({
    String? id,
    String? planId,
    String? planName,
    String? client,
    String? project,
    String? contact,
    String? publicNotes,
    String? internalNotes,
    String? payment,
    String? validUntil,
    String? assessment,
    int? baseCents,
    int? revision,
    int? stage,
    bool? starting,
    bool? scopeChanged,
    bool? priceConfirmed,
    List<ServiceItem>? services,
    List<Discount>? discounts,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Quote(
    id: id ?? this.id,
    planId: planId ?? this.planId,
    planName: planName ?? this.planName,
    client: client ?? this.client,
    project: project ?? this.project,
    contact: contact ?? this.contact,
    publicNotes: publicNotes ?? this.publicNotes,
    internalNotes: internalNotes ?? this.internalNotes,
    payment: payment ?? this.payment,
    validUntil: validUntil ?? this.validUntil,
    assessment: assessment ?? this.assessment,
    baseCents: baseCents ?? this.baseCents,
    revision: revision ?? this.revision,
    stage: stage ?? this.stage,
    starting: starting ?? this.starting,
    scopeChanged: scopeChanged ?? this.scopeChanged,
    priceConfirmed: priceConfirmed ?? this.priceConfirmed,
    services: services ?? this.services,
    discounts: discounts ?? this.discounts,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Map<String, Object?> toJson() => {
    'id': id,
    'planId': planId,
    'planName': planName,
    'client': client,
    'project': project,
    'contact': contact,
    'publicNotes': publicNotes,
    'internalNotes': internalNotes,
    'payment': payment,
    'validUntil': validUntil,
    'assessment': assessment,
    'baseCents': baseCents,
    'revision': revision,
    'stage': stage,
    'starting': starting,
    'scopeChanged': scopeChanged,
    'priceConfirmed': priceConfirmed,
    'services': services.map((s) => s.toJson()).toList(),
    'discounts': discounts.map((d) => d.toJson()).toList(),
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };
  factory Quote.fromJson(Map<String, dynamic> j) {
    final q = Quote(
      id: j['id'] as String,
      planId: j['planId'] as String,
      planName: j['planName'] as String,
      client: j['client'] as String,
      project: j['project'] as String,
      contact: j['contact'] as String,
      publicNotes: j['publicNotes'] as String,
      internalNotes: j['internalNotes'] as String,
      payment: j['payment'] as String,
      validUntil: j['validUntil'] as String,
      assessment: j['assessment'] as String,
      baseCents: j['baseCents'] as int,
      revision: j['revision'] as int,
      stage: j['stage'] as int,
      starting: j['starting'] as bool,
      scopeChanged: j['scopeChanged'] as bool,
      priceConfirmed: j['priceConfirmed'] as bool,
      services: (j['services'] as List)
          .map((s) => ServiceItem.fromJson(Map<String, dynamic>.from(s as Map)))
          .toList(),
      discounts: (j['discounts'] as List)
          .map((d) => Discount.fromJson(Map<String, dynamic>.from(d as Map)))
          .toList(),
      createdAt: DateTime.parse(j['createdAt'] as String),
      updatedAt: DateTime.parse(j['updatedAt'] as String),
    );
    final error = q.validate(requireClient: false);
    if (error != null) throw FormatException(error);
    return q;
  }
}
