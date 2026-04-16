import 'package:fpdart/fpdart.dart';

import '../entities/advice_entity.dart';
import '../failures/failures.dart';
import '../repositories/favorites_repository.dart';

/// Entfernt einen Advice aus den Favoriten.
///
/// Gibt die aktualisierte Liste zurück.
class RemoveFavorite {
  const RemoveFavorite({required this.repository});

  final FavoritesRepository repository;

  Future<Either<Failure, List<AdviceEntity>>> call(String id) =>
      repository.removeFavorite(id);
}
