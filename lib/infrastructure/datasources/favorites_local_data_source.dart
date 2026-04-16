import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/advice_model.dart';

/// Vertrag der lokalen Favoriten-Persistenz.
abstract class FavoritesLocalDataSource {
  Future<List<AdviceModel>> getAll();
  Future<List<AdviceModel>> save(AdviceModel advice);
  Future<List<AdviceModel>> remove(String id);
  Future<bool> contains(String id);
}

/// Implementierung mit [SharedPreferences].
///
/// Favoriten werden als JSON-String-Liste gespeichert. Jeder Eintrag
/// ist ein JSON-Objekt, das über `AdviceModel.toJson` / `fromJson`
/// serialisiert wird. Dadurch bleiben alle Felder (id, text, source,
/// category) erhalten.
class FavoritesLocalDataSourceImpl implements FavoritesLocalDataSource {
  FavoritesLocalDataSourceImpl({required this.prefs});

  final SharedPreferences prefs;

  static const _key = 'FAVORITE_ADVICES';

  @override
  Future<List<AdviceModel>> getAll() async {
    final raw = prefs.getStringList(_key);
    if (raw == null || raw.isEmpty) return const [];
    return raw
        .map((s) => AdviceModel.fromJson(
              jsonDecode(s) as Map<String, dynamic>,
            ))
        .toList(growable: false);
  }

  @override
  Future<List<AdviceModel>> save(AdviceModel advice) async {
    final current = await getAll();

    // Duplikat-Schutz: Wenn die ID schon drin ist, nichts tun.
    if (current.any((a) => a.id == advice.id)) return current;

    final updated = [...current, advice];
    await _persist(updated);
    return updated;
  }

  @override
  Future<List<AdviceModel>> remove(String id) async {
    final current = await getAll();
    final updated = current.where((a) => a.id != id).toList(growable: false);
    await _persist(updated);
    return updated;
  }

  @override
  Future<bool> contains(String id) async {
    final current = await getAll();
    return current.any((a) => a.id == id);
  }

  Future<void> _persist(List<AdviceModel> favorites) async {
    final raw = favorites
        .map((a) => jsonEncode(a.toJson()))
        .toList(growable: false);
    await prefs.setStringList(_key, raw);
  }
}
