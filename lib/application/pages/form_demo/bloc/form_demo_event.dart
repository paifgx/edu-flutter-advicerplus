import 'package:equatable/equatable.dart';

/// Events fuer den reaktiven Waehrungsrechner.
sealed class FormDemoEvent extends Equatable {
  const FormDemoEvent();

  @override
  List<Object?> get props => [];
}

/// User hat einen Betrag in einem Waehrungsfeld geaendert.
class AmountChanged extends FormDemoEvent {
  const AmountChanged({required this.currency, required this.amount});

  /// Waehrungscode, z.B. 'EUR', 'USD'.
  final String currency;

  /// Eingegebener Betrag.
  final double amount;

  @override
  List<Object?> get props => [currency, amount];
}

/// Interne Debounce-Ausloesung: jetzt tatsaechlich "remote" umrechnen.
class ConversionRequested extends FormDemoEvent {
  const ConversionRequested({required this.currency, required this.amount});

  final String currency;
  final double amount;

  @override
  List<Object?> get props => [currency, amount];
}

/// Alle Felder zuruecksetzen.
class FormReset extends FormDemoEvent {
  const FormReset();
}
