import 'package:fpdart/fpdart.dart';

import '../entities/advice_entity.dart';
import '../failures/failures.dart';
import '../repositories/favorites_repository.dart';

/// Speichert einen Advice als Favorit.
///
/// Gibt die aktualisierte Liste aller Favoriten zurück, damit die UI
/// sofort den neuen Stand anzeigen kann.
class SaveFavorite {
  const SaveFavorite({required this.repository});

  final FavoritesRepository repository;

  Future<Either<Failure, List<AdviceEntity>>> call(AdviceEntity advice) =>
      repository.saveFavorite(advice);
}
