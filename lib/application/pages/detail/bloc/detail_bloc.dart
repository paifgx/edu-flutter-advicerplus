import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../domain/usecases/get_related_advices.dart';
import 'detail_event.dart';
import 'detail_state.dart';

/// Lädt verwandte Advices zu einem gegebenen Eintrag.
class DetailBloc extends Bloc<DetailEvent, DetailState> {
  DetailBloc({required this.getRelatedAdvices}) : super(const DetailInitial()) {
    on<DetailRelatedLoadRequested>(_onRelatedLoadRequested);
  }

  final GetRelatedAdvices getRelatedAdvices;

  Future<void> _onRelatedLoadRequested(
    DetailRelatedLoadRequested event,
    Emitter<DetailState> emit,
  ) async {
    emit(const DetailLoading());

    final result = await getRelatedAdvices(event.center);

    result.fold(
      (failure) => emit(DetailError(failure: failure)),
      (related) => emit(DetailLoaded(related: related)),
    );
  }
}
