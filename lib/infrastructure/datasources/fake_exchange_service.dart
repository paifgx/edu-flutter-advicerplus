import 'dart:math';

/// Simuliert einen Remote-Waehrungsrechner-Service.
///
/// In einer echten App wuerde hier ein HTTP-Call an eine Wechselkurs-API
/// stehen. Wir faken das mit [Future.delayed] und festen Kursen plus
/// einer kleinen Zufallsschwankung, damit es sich "lebendig" anfuehlt.
class FakeExchangeService {
  FakeExchangeService();

  final _random = Random();

  /// Basis-Kurse relativ zu EUR.
  static const _baseRatesFromEur = <String, double>{
    'EUR': 1.0,
    'USD': 1.0827,
    'CHF': 0.9391,
    'GBP': 0.8594,
  };

  /// Wandelt [amount] von [fromCurrency] in alle anderen Waehrungen um.
  ///
  /// Simuliert Netzwerk-Latenz (400–800 ms) und eine kleine
  /// Markt-Schwankung von +/- 0.5 %.
  Future<Map<String, double>> convert(
    String fromCurrency,
    double amount,
  ) async {
    // Simulierte Netzwerk-Latenz
    final delay = 400 + _random.nextInt(400);
    await Future.delayed(Duration(milliseconds: delay));

    final fromRate = _baseRatesFromEur[fromCurrency];
    if (fromRate == null) {
      throw Exception('Unbekannte Waehrung: $fromCurrency');
    }

    // Betrag in EUR umrechnen
    final eurAmount = amount / fromRate;

    // Ergebnis fuer jede Waehrung mit leichter Schwankung
    return {
      for (final entry in _baseRatesFromEur.entries)
        entry.key: entry.key == fromCurrency
            ? amount
            : _round(eurAmount * entry.value * _jitter()),
    };
  }

  /// +/- 0.5 % Schwankung.
  double _jitter() => 1.0 + (_random.nextDouble() - 0.5) * 0.01;

  double _round(double v) => double.parse(v.toStringAsFixed(2));

  /// Liefert die aktuellen (simulierten) Wechselkurse.
  Map<String, double> get baseRates => Map.unmodifiable(_baseRatesFromEur);
}
