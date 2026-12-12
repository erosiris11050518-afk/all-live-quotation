import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:sembast/sembast_io.dart';
import 'package:sembast_web/sembast_web.dart';

import '../models/quote.dart';

class RevisionConflict implements Exception {
  @override
  String toString() => '此报价已在其他窗口修改。请重新读取，或另存为新报价。';
}

class QuoteStore {
  QuoteStore(this.db);
  final Database db;
  final _quotes = stringMapStoreFactory.store('quotes');
  final _settings = stringMapStoreFactory.store('settings');
  static Future<QuoteStore> open() async {
    if (kIsWeb) {
      return QuoteStore(
        await databaseFactoryWeb.openDatabase('all-live-quotes-v1'),
      );
    }
    final folder = await getApplicationSupportDirectory();
    await folder.create(recursive: true);
    return QuoteStore(
      await databaseFactoryIo.openDatabase(
        path.join(folder.path, 'quotes-v1.db'),
      ),
    );
  }

  Future<List<Quote>> all() async {
    final rows = await _quotes.find(
      db,
      finder: Finder(sortOrders: [SortOrder('updatedAt', false)]),
    );
    return rows.map((r) => Quote.fromJson(r.value)).toList();
  }

  Future<Quote> save(Quote quote) async {
    final error = quote.validate();
    if (error != null) throw FormatException(error);
    return db.transaction((txn) async {
      final previous = await _quotes.record(quote.id).get(txn);
      if ((previous == null && quote.revision != 0) ||
          (previous != null && previous['revision'] != quote.revision)) {
        throw RevisionConflict();
      }
      final saved = quote.copyWith(
        revision: quote.revision + 1,
        updatedAt: DateTime.now(),
      );
      await _quotes.record(saved.id).put(txn, saved.toJson());
      return saved;
    });
  }

  Future<void> delete(Quote quote) => db.transaction((txn) async {
    final old = await _quotes.record(quote.id).get(txn);
    if (old == null || old['revision'] != quote.revision) {
      throw RevisionConflict();
    }
    await _quotes.record(quote.id).delete(txn);
  });
  Future<Map<String, int>> prices() async {
    final data = await _settings.record('prices').get(db);
    return data == null ? {} : data.map((k, v) => MapEntry(k, v as int));
  }

  Future<void> setPrices(Map<String, int> prices) async {
    if (prices.values.any((n) => n < 0 || n > 9999999999)) {
      throw const FormatException('价格无效');
    }
    await _settings.record('prices').put(db, prices);
  }

  Future<String> backup() async => jsonEncode({
    'format': 'all-live-quotes',
    'version': 1,
    'quotes': (await all()).map((q) => q.toJson()).toList(),
  });
  // Imports create new identities: a backup can never overwrite a newer quote.
  Future<int> importBackup(String source) async {
    if (source.length > 10 * 1024 * 1024) {
      throw const FormatException('备份文件不能超过 10 MB');
    }
    final data = jsonDecode(source);
    if (data is! Map ||
        data['format'] != 'all-live-quotes' ||
        data['version'] != 1 ||
        data['quotes'] is! List) {
      throw const FormatException('不是受支持的 ALL LIVE 备份');
    }
    final rows = data['quotes'] as List;
    if (rows.length > 1000) throw const FormatException('一次最多导入 1,000 份报价');
    final now = DateTime.now();
    final imported = rows.map((j) {
      final q = Quote.fromJson(Map<String, dynamic>.from(j as Map));
      final error = q.validate();
      if (error != null) throw FormatException(error);
      return q.copyWith(id: newId(), revision: 1, updatedAt: now);
    }).toList();
    await db.transaction((txn) async {
      for (final q in imported) {
        await _quotes.record(q.id).add(txn, q.toJson());
      }
    });
    return imported.length;
  }
}
