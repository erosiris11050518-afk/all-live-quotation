import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/quote.dart';

class Plan {
  Plan({
    required this.id,
    required this.name,
    required this.intro,
    required this.audience,
    required this.priceCents,
    required this.starting,
    required this.items,
  });
  final String id, name, intro, audience;
  final int priceCents;
  final bool starting;
  final List<String> items;
  factory Plan.fromJson(Map<String, dynamic> j) => Plan(
    id: j['id'],
    name: j['name'],
    intro: j['intro'],
    audience: j['audience'],
    priceCents: j['priceCents'],
    starting: j['starting'],
    items: List<String>.from(j['items']),
  );
}

class Catalog {
  Catalog(this.data)
    : plans = (data['plans'] as List)
          .map((j) => Plan.fromJson(Map<String, dynamic>.from(j)))
          .toList();
  final Map<String, dynamic> data;
  final List<Plan> plans;
  String text(String key) => data[key] as String;
  List<String> strings(String key) => List<String>.from(data[key]);
  List<Map<String, dynamic>> get modules => (data['modules'] as List)
      .map((m) => Map<String, dynamic>.from(m))
      .toList();
  static Future<Catalog> load() async => Catalog(
    jsonDecode(await rootBundle.loadString('assets/catalog.json'))
        as Map<String, dynamic>,
  );
  Quote draft(Plan plan, {int? price}) {
    final now = DateTime.now();
    return Quote(
      id: newId(),
      planId: plan.id,
      planName: plan.name,
      client: '',
      project: '',
      baseCents: price ?? plan.priceCents,
      starting: plan.starting,
      services: plan.items.map(ServiceItem.new).toList(),
      discounts: strings('discounts').map(Discount.new).toList(),
      createdAt: now,
      updatedAt: now,
      validUntil: dateLabel(now.add(const Duration(days: 30))),
    );
  }
}
