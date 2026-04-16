import 'dart:math';

import '../models/advice_model.dart';

/// Vertrag der lokalen Datenquelle.
///
/// Heute eine in-memory-Liste mit künstlicher Latenz und gelegentlichen
/// Fehlern. Morgen (Tag 4) wandert das auf eine echte API hinter
/// [AdviceRemoteDataSource]. Das Repository kann beide kombinieren,
/// ohne dass UI oder Domain etwas merken.
abstract class AdviceLocalDataSource {
  Future<AdviceModel> getRandomAdvice();
  Future<List<AdviceModel>> getAllAdvices();
  Future<List<AdviceModel>> getRelatedAdvices(AdviceModel center, {int limit = 4});
}

/// Konkrete Implementierung: hartcodierte Liste, simulierte Latenz,
/// 15 % Fehlerwahrscheinlichkeit beim "Random Advice"-Pfad.
class AdviceLocalDataSourceImpl implements AdviceLocalDataSource {
  AdviceLocalDataSourceImpl({
    Random? random,
    Duration latency = const Duration(milliseconds: 1400),
    double errorProbability = 0.15,
  })  : _random = random ?? Random(),
        _latency = latency,
        _errorProbability = errorProbability;

  final Random _random;
  final Duration _latency;
  final double _errorProbability;

  @override
  Future<AdviceModel> getRandomAdvice() async {
    await Future<void>.delayed(_latency);
    if (_random.nextDouble() < _errorProbability) {
      throw const _SimulatedDataSourceException('Random advice failed.');
    }
    final index = _random.nextInt(_seedAdvices.length);
    return _seedAdvices[index];
  }

  @override
  Future<List<AdviceModel>> getAllAdvices() async {
    // Bibliothek darf etwas schneller laden als der Random-Pfad.
    await Future<void>.delayed(const Duration(milliseconds: 250));
    return List.unmodifiable(_seedAdvices);
  }

  @override
  Future<List<AdviceModel>> getRelatedAdvices(
    AdviceModel center, {
    int limit = 4,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 120));
    final related = _seedAdvices
        .where((a) => a.category == center.category && a.id != center.id)
        .take(limit)
        .toList(growable: false);
    return related;
  }

  // ---------------------------------------------------------------------
  // Statisches "Seeding". Wandert an Tag 4 hinter einen HTTP-Endpoint.
  // ---------------------------------------------------------------------
  static const List<AdviceModel> _seedAdvices = <AdviceModel>[
    AdviceModel(
      id: '1',
      text:
          'Wenn du nicht weißt, wo du anfangen sollst: Schreib den kleinsten Code, der noch Sinn ergibt.',
      source: 'Team Notizen',
      category: 'Produktivität',
    ),
    AdviceModel(
      id: '2',
      text:
          'Ein guter Commit erzählt eine Geschichte. Wenn der Titel wie ein Roman klingt, ist er zu lang.',
      source: 'Git Kultur',
      category: 'Teamarbeit',
    ),
    AdviceModel(
      id: '3',
      text:
          'Debugging ist Detektivarbeit: erst reproduzieren, dann Hypothesen, dann messen.',
      source: 'Altweisheit',
      category: 'Qualität',
    ),
    AdviceModel(
      id: '4',
      text:
          'Wenn zwei Teile deines Codes denselben Namen brauchen, brauchen sie vielleicht eine gemeinsame Abstraktion.',
      source: 'Refactoring',
      category: 'Architektur',
    ),
    AdviceModel(
      id: '5',
      text:
          'Performance ist selten Magie. Meist ist es: weniger Arbeit pro Frame und weniger unnötige Rebuilds.',
      source: 'UI Performance',
      category: 'Flutter',
    ),
    AdviceModel(
      id: '6',
      text:
          'Schreibe Code für den Leser von nächster Woche. Der Leser bist oft du selbst.',
      source: 'Lesbarkeit',
      category: 'Qualität',
    ),
    AdviceModel(
      id: '7',
      text:
          'Ein Feature ist erst fertig, wenn es auch scheitern kann – und der Nutzer versteht, was passiert.',
      source: 'UX',
      category: 'Produkt',
    ),
    AdviceModel(
      id: '8',
      text:
          'Tests sind keine Versicherung gegen Bugs, aber sie sind eine Landkarte für mutige Änderungen.',
      source: 'Testing',
      category: 'Qualität',
    ),
    AdviceModel(
      id: '9',
      text:
          'Wenn du denselben Kommentar dreimal schreiben willst, ist es Zeit für eine Funktion oder ein Widget.',
      source: 'DRY',
      category: 'Wartbarkeit',
    ),
    AdviceModel(
      id: '10',
      text:
          'Gute Defaults sparen Meetings. Schlechte Defaults erzeugen Meetings.',
      source: 'Konventionen',
      category: 'Teamarbeit',
    ),
    AdviceModel(
      id: '11',
      text:
          'State Management beginnt im Kopf: was gehört zusammen, was ändert sich wann, wer darf es ändern?',
      source: 'Mental Model',
      category: 'Flutter',
    ),
    AdviceModel(
      id: '12',
      text:
          'Ein sauberer Startpunkt ist keine Luxusidee. Er ist der billigste Weg, morgen schneller zu sein.',
      source: 'Schulung',
      category: 'Produktivität',
    ),
    AdviceModel(
      id: '13',
      text:
          'Wenn du nicht sicher bist, ob etwas synchron oder asynchron ist: behandle es so, als wäre es asynchron.',
      source: 'Async Basics',
      category: 'Flutter',
    ),
    AdviceModel(
      id: '14',
      text:
          'Kleine Schritte schlagen große Sprünge, wenn man am Ende doch nur wieder zurückspringt.',
      source: 'Iteration',
      category: 'Produktivität',
    ),
  ];
}

/// Interne Exception der DataSource. Wird im Repository in eine
/// passende [Failure] übersetzt und verlässt nie den Data-Layer.
class _SimulatedDataSourceException implements Exception {
  const _SimulatedDataSourceException(this.message);
  final String message;

  @override
  String toString() => 'SimulatedDataSourceException: $message';
}
