import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/get_favorites.dart';
import '../../domain/usecases/remove_favorite.dart';
import '../../domain/usecases/save_favorite.dart';
import 'favorites_event.dart';
import 'favorites_state.dart';

/// BLoC für die Favoriten-Verwaltung.
///
/// Events rein, States raus — wie beim AdviceBloc. Jedes Event hat
/// einen eigenen Handler, der den passenden UseCase aufruft und das
/// Ergebnis per `fold` in einen State übersetzt.
class FavoritesBloc extends Bloc<FavoritesEvent, FavoritesState> {
  FavoritesBloc({
    required this.getFavorites,
    required this.saveFavorite,
    required this.removeFavorite,
  }) : super(const FavoritesInitial()) {
    on<FavoritesLoadRequested>(_onLoadRequested);
    on<FavoriteAdded>(_onAdded);
    on<FavoriteRemoved>(_onRemoved);
  }

  final GetFavorites getFavorites;
  final SaveFavorite saveFavorite;
  final RemoveFavorite removeFavorite;

  Future<void> _onLoadRequested(
    FavoritesLoadRequested event,
    Emitter<FavoritesState> emit,
  ) async {
    emit(const FavoritesLoading());
    final result = await getFavorites();
    result.fold(
      (failure) => emit(FavoritesError(failure: failure)),
      (favorites) => emit(FavoritesLoaded(favorites: favorites)),
    );
  }

  Future<void> _onAdded(
    FavoriteAdded event,
    Emitter<FavoritesState> emit,
  ) async {
    // Duplikat-Check über den aktuellen State.
    final currentState = state;
    if (currentState is FavoritesLoaded &&
        currentState.contains(event.advice.id)) {
      // Bereits vorhanden — FavoriteSaved mit added=false signalisiert
      // der UI, dass nichts Neues passiert ist.
      emit(FavoriteSaved(favorites: currentState.favorites, added: false));
      return;
    }

    final result = await saveFavorite(event.advice);
    result.fold(
      (failure) => emit(FavoritesError(failure: failure)),
      (favorites) => emit(FavoriteSaved(favorites: favorites, added: true)),
    );
  }

  Future<void> _onRemoved(
    FavoriteRemoved event,
    Emitter<FavoritesState> emit,
  ) async {
    final result = await removeFavorite(event.id);
    result.fold(
      (failure) => emit(FavoritesError(failure: failure)),
      (favorites) => emit(FavoritesLoaded(favorites: favorites)),
    );
  }

  /// Synchroner Check, ob ein Advice aktuell Favorit ist.
  bool isFavorite(String id) {
    final currentState = state;
    return currentState is FavoritesLoaded && currentState.contains(id);
  }
}
