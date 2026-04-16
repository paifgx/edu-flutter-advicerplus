import 'package:equatable/equatable.dart';

import '../../../../domain/entities/advice_entity.dart';
import '../../../../domain/failures/failures.dart';

/// Zustände der Bibliothek.
///
/// Die Suchanfrage [query] wandert durch alle States, damit das
/// Suchfeld nach einem Reload nicht wieder leer wirkt.
sealed class LibraryState extends Equatable {
  const LibraryState({this.query = ''});

  final String query;

  @override
  List<Object?> get props => [query];
}

class LibraryInitial extends LibraryState {
  const LibraryInitial();
}

class LibraryLoading extends LibraryState {
  const LibraryLoading({super.query});
}

class LibraryLoaded extends LibraryState {
  const LibraryLoaded({
    required this.advices,
    required this.totalCount,
    super.query,
  });

  final List<AdviceEntity> advices;
  final int totalCount;

  bool get hasFilter => query.trim().isNotEmpty;
  bool get isEmpty => advices.isEmpty;

  @override
  List<Object?> get props => [advices, totalCount, query];
}

class LibraryError extends LibraryState {
  const LibraryError({required this.failure, super.query});

  final Failure failure;

  @override
  List<Object?> get props => [failure, query];
}
