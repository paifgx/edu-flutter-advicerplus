import 'package:equatable/equatable.dart';

/// State fuer den reaktiven Waehrungsrechner.
///
/// [activeCurrency] zeigt an, welches Feld gerade bearbeitet wird.
/// Nur die *anderen* Felder werden vom Remote-Ergebnis ueberschrieben.
class FormDemoState extends Equatable {
  const FormDemoState({
    this.amounts = const {'EUR': 0, 'USD': 0, 'CHF': 0, 'GBP': 0},
    this.activeCurrency,
    this.isCalculating = false,
    this.conversionCount = 0,
    this.error,
  });

  /// Aktuelle Betraege pro Waehrung.
  final Map<String, double> amounts;

  /// Welches Feld hat die letzte Aenderung ausgeloest?
  final String? activeCurrency;

  /// Laeuft gerade eine "Remote"-Berechnung?
  final bool isCalculating;

  /// Zaehler: wie viele Remote-Calls wurden bisher gemacht.
  final int conversionCount;

  /// Optionaler Fehlertext.
  final String? error;

  // ---------------------------------------------------------------------------
  // Waehrungs-Metadaten
  // ---------------------------------------------------------------------------

  static const currencyMeta = <String, ({String label, String symbol, String flag})>{
    'EUR': (label: 'Euro', symbol: '\u20AC', flag: '\u{1F1EA}\u{1F1FA}'),
    'USD': (label: 'US-Dollar', symbol: '\$', flag: '\u{1F1FA}\u{1F1F8}'),
    'CHF': (label: 'Franken', symbol: 'CHF', flag: '\u{1F1E8}\u{1F1ED}'),
    'GBP': (label: 'Pfund', symbol: '\u00A3', flag: '\u{1F1EC}\u{1F1E7}'),
  };

  /// Sortierte Liste der Waehrungscodes.
  static const currencies = ['EUR', 'USD', 'CHF', 'GBP'];

  FormDemoState copyWith({
    Map<String, double>? amounts,
    String? activeCurrency,
    bool? isCalculating,
    int? conversionCount,
    String? error,
    bool clearError = false,
  }) {
    return FormDemoState(
      amounts: amounts ?? this.amounts,
      activeCurrency: activeCurrency ?? this.activeCurrency,
      isCalculating: isCalculating ?? this.isCalculating,
      conversionCount: conversionCount ?? this.conversionCount,
      error: clearError ? null : (error ?? this.error),
    );
  }

  @override
  List<Object?> get props =>
      [amounts, activeCurrency, isCalculating, conversionCount, error];
}
