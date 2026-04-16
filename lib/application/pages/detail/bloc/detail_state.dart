import 'package:equatable/equatable.dart';

import '../../../../domain/entities/advice_entity.dart';
import '../../../../domain/failures/failures.dart';

/// Zustände für den Detail-Screen.
///
/// "related" wird asynchron nachgeladen — der Detail-Eintrag selbst
/// kommt synchron per Konstruktor, weil er beim Push schon bekannt ist.
sealed class DetailState extends Equatable {
  const DetailState();

  @override
  List<Object?> get props => const [];
}

class DetailInitial extends DetailState {
  const DetailInitial();
}

class DetailLoading extends DetailState {
  const DetailLoading();
}

class DetailLoaded extends DetailState {
  const DetailLoaded({required this.related});

  final List<AdviceEntity> related;

  @override
  List<Object?> get props => [related];
}

class DetailError extends DetailState {
  const DetailError({required this.failure});

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
