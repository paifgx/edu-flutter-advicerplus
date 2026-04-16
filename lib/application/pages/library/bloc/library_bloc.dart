import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../domain/usecases/get_all_advices.dart';
import '../../../../domain/usecases/search_advices.dart';
import 'library_event.dart';
import 'library_state.dart';

/// Verwaltet Listen-Daten und Suchanfrage der Bibliothek.
class LibraryBloc extends Bloc<LibraryEvent, LibraryState> {
  LibraryBloc({
    required this.getAllAdvices,
    required this.searchAdvices,
  }) : super(const LibraryInitial()) {
    on<LibraryLoadAllRequested>(_onLoadAllRequested);
    on<LibraryQueryChanged>(_onQueryChanged);
  }

  final GetAllAdvices getAllAdvices;
  final SearchAdvices searchAdvices;

  Future<void> _onLoadAllRequested(
    LibraryLoadAllRequested event,
    Emitter<LibraryState> emit,
  ) async {
    emit(const LibraryLoading());

    final result = await getAllAdvices();

    result.fold(
      (failure) => emit(LibraryError(failure: failure)),
      (advices) => emit(
        LibraryLoaded(
          advices: advices,
          totalCount: advices.length,
        ),
      ),
    );
  }

  Future<void> _onQueryChanged(
    LibraryQueryChanged event,
    Emitter<LibraryState> emit,
  ) async {
    final query = event.query;
    final knownTotal = state is LibraryLoaded
        ? (state as LibraryLoaded).totalCount
        : 0;

    emit(LibraryLoading(query: query));

    final result = await searchAdvices(query);

    result.fold(
      (failure) => emit(LibraryError(failure: failure, query: query)),
      (advices) => emit(
        LibraryLoaded(
          advices: advices,
          totalCount: knownTotal == 0 ? advices.length : knownTotal,
          query: query,
        ),
      ),
    );
  }
}
