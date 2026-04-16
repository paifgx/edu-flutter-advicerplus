import 'package:equatable/equatable.dart';

import '../../domain/entities/advice_entity.dart';
import '../../domain/failures/failures.dart';

/// States für den [FavoritesBloc].
sealed class FavoritesState extends Equatable {
  const FavoritesState();

  @override
  List<Object?> get props => [];
}

/// Noch nie geladen.
class FavoritesInitial extends FavoritesState {
  const FavoritesInitial();
}

/// Wird gerade geladen (erster Load oder nach Änderung).
class FavoritesLoading extends FavoritesState {
  const FavoritesLoading();
}

/// Favoriten erfolgreich geladen.
class FavoritesLoaded extends FavoritesState {
  const FavoritesLoaded({required this.favorites});

  final List<AdviceEntity> favorites;

  /// Prüft, ob ein Advice mit [id] in den Favoriten enthalten ist.
  bool contains(String id) => favorites.any((a) => a.id == id);

  bool get isEmpty => favorites.isEmpty;
  int get count => favorites.length;

  @override
  List<Object?> get props => [favorites];
}

/// Speichern war erfolgreich — die UI kann ein SnackBar zeigen.
///
/// Erbt von [FavoritesLoaded], damit der BlocBuilder die Liste
/// trotzdem korrekt darstellt. Das [added]-Flag signalisiert, ob
/// ein neuer Eintrag hinzukam oder ob er bereits vorhanden war.
class FavoriteSaved extends FavoritesLoaded {
  const FavoriteSaved({required super.favorites, required this.added});

  /// `true` wenn neu gespeichert, `false` wenn bereits vorhanden (Duplikat).
  final bool added;

  @override
  List<Object?> get props => [favorites, added];
}

/// Fehler beim Laden oder Speichern.
class FavoritesError extends FavoritesState {
  const FavoritesError({required this.failure});

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
