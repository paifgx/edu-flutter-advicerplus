import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../infrastructure/datasources/fake_exchange_service.dart';
import 'form_demo_event.dart';
import 'form_demo_state.dart';

/// BLoC fuer den reaktiven Waehrungsrechner.
///
/// Zeigt, wie Eingaben in einem Feld sofort eine (gefakte)
/// Remote-Berechnung ausloesen und die anderen Felder aktualisieren.
///
/// Debounce: Schnelles Tippen loest nur *einen* Remote-Call aus,
/// nicht einen pro Tastendruck. Das Quellfeld wird trotzdem sofort
/// aktualisiert (optimistic UI).
class FormDemoBloc extends Bloc<FormDemoEvent, FormDemoState> {
  FormDemoBloc({required this.exchangeService})
      : super(const FormDemoState()) {
    on<AmountChanged>(_onAmountChanged);
    on<ConversionRequested>(_onConversionRequested);
    on<FormReset>(_onReset);
  }

  final FakeExchangeService exchangeService;
  Timer? _debounce;

  /// 1. Quellfeld sofort aktualisieren (optimistic).
  /// 2. Debounce-Timer starten fuer den Remote-Call.
  void _onAmountChanged(
    AmountChanged event,
    Emitter<FormDemoState> emit,
  ) {
    // Sofort das getippte Feld im State aktualisieren
    final updated = Map<String, double>.from(state.amounts);
    updated[event.currency] = event.amount;

    emit(state.copyWith(
      amounts: updated,
      activeCurrency: event.currency,
      isCalculating: true,
      clearError: true,
    ));

    // Vorherigen Timer abbrechen, neuen starten
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      add(ConversionRequested(
        currency: event.currency,
        amount: event.amount,
      ));
    });
  }

  /// Remote-Berechnung ausfuehren und alle Felder aktualisieren.
  Future<void> _onConversionRequested(
    ConversionRequested event,
    Emitter<FormDemoState> emit,
  ) async {
    try {
      final result = await exchangeService.convert(
        event.currency,
        event.amount,
      );

      emit(state.copyWith(
        amounts: result,
        isCalculating: false,
        conversionCount: state.conversionCount + 1,
      ));
    } on Exception catch (e) {
      emit(state.copyWith(
        isCalculating: false,
        error: 'Umrechnung fehlgeschlagen: $e',
      ));
    }
  }

  void _onReset(FormReset event, Emitter<FormDemoState> emit) {
    _debounce?.cancel();
    emit(const FormDemoState());
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }
}
