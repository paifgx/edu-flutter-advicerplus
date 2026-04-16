import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../domain/entities/advice_entity.dart';
import '../../../../domain/usecases/get_random_advice.dart';
import 'advice_event.dart';
import 'advice_state.dart';

/// Orchestriert das Laden eines zufälligen Advices und pflegt den
/// Verlauf der zuletzt geladenen Einträge.
///
/// Bewusst als BLoC modelliert, weil:
/// - der User ein klares Event auslöst, das man im BlocObserver
///   nachvollziehen können soll,
/// - das Pattern "Loading → Loaded/Error" sich gut in einem
///   on-Handler abbilden lässt,
/// - es Tag-3-Pflicht ist, mindestens einen klassischen BLoC zu haben.
class AdviceBloc extends Bloc<AdviceEvent, AdviceState> {
  AdviceBloc({required this.getRandomAdvice})
      : super(const AdviceInitial()) {
    on<AdviceRequested>(_onRequested);
  }

  final GetRandomAdvice getRandomAdvice;

  static const int _maxRecent = 5;

  Future<void> _onRequested(
    AdviceRequested event,
    Emitter<AdviceState> emit,
  ) async {
    emit(AdviceLoading(recent: state.recent));

    final result = await getRandomAdvice();

    result.fold(
      (failure) => emit(AdviceError(failure: failure, recent: state.recent)),
      (advice) {
        final updatedRecent = _updatedRecent(state.recent, advice);
        emit(AdviceLoaded(current: advice, recent: updatedRecent));
      },
    );
  }

  /// Schiebt [advice] vorne in die Verlaufsliste und entfernt Duplikate.
  /// Begrenzt die Liste auf [_maxRecent] Einträge.
  List<AdviceEntity> _updatedRecent(
    List<AdviceEntity> previous,
    AdviceEntity advice,
  ) {
    final next = <AdviceEntity>[
      advice,
      ...previous.where((a) => a.id != advice.id),
    ];
    if (next.length > _maxRecent) {
      return next.sublist(0, _maxRecent);
    }
    return next;
  }
}
