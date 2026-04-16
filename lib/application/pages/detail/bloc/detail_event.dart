import 'package:equatable/equatable.dart';

import '../../../../domain/entities/advice_entity.dart';

/// Events des Detail-Screens (asynchroner Teil: verwandte Einträge).
sealed class DetailEvent extends Equatable {
  const DetailEvent();

  @override
  List<Object?> get props => const [];
}

/// Verwandte Advices zu [center] laden.
class DetailRelatedLoadRequested extends DetailEvent {
  const DetailRelatedLoadRequested(this.center);

  final AdviceEntity center;

  @override
  List<Object?> get props => [center];
}
