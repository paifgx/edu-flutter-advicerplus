import 'package:equatable/equatable.dart';

import '../../../../domain/entities/advice_entity.dart';
import '../../../../domain/failures/failures.dart';

/// State-Maschine für den Home-Screen.
///
/// Alle Subtypen tragen die [recent]-Liste als gemeinsamen Zustand,
/// damit der Verlauf nicht beim Zustandswechsel verloren geht
/// (analog zum Login-Beispiel im Aufgabenblatt).
sealed class AdviceState extends Equatable {
  const AdviceState({this.recent = const []});

  final List<AdviceEntity> recent;

  @override
  List<Object?> get props => [recent];
}

class AdviceInitial extends AdviceState {
  const AdviceInitial({super.recent});
}

class AdviceLoading extends AdviceState {
  const AdviceLoading({required super.recent});
}

class AdviceLoaded extends AdviceState {
  const AdviceLoaded({required this.current, required super.recent});

  final AdviceEntity current;

  @override
  List<Object?> get props => [current, recent];
}

class AdviceError extends AdviceState {
  const AdviceError({required this.failure, required super.recent});

  final Failure failure;

  @override
  List<Object?> get props => [failure, recent];
}
