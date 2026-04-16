import 'package:equatable/equatable.dart';

import '../../domain/entities/advice_entity.dart';

/// Events für den [FavoritesBloc].
sealed class FavoritesEvent extends Equatable {
  const FavoritesEvent();

  @override
  List<Object?> get props => [];
}

/// Favoriten aus der lokalen Persistenz laden.
class FavoritesLoadRequested extends FavoritesEvent {
  const FavoritesLoadRequested();
}

/// Einen Advice als Favorit speichern.
class FavoriteAdded extends FavoritesEvent {
  const FavoriteAdded({required this.advice});

  final AdviceEntity advice;

  @override
  List<Object?> get props => [advice];
}

/// Einen Favorit anhand seiner ID entfernen.
class FavoriteRemoved extends FavoritesEvent {
  const FavoriteRemoved({required this.id});

  final String id;

  @override
  List<Object?> get props => [id];
}
