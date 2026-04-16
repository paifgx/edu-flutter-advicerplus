import 'package:fpdart/fpdart.dart';

import '../entities/advice_entity.dart';
import '../failures/failures.dart';
import '../repositories/favorites_repository.dart';

/// Gibt alle lokal gespeicherten Favoriten zurück.
class GetFavorites {
  const GetFavorites({required this.repository});

  final FavoritesRepository repository;

  Future<Either<Failure, List<AdviceEntity>>> call() =>
      repository.getFavorites();
}
