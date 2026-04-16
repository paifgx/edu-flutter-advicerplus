import 'package:fpdart/fpdart.dart';

import '../entities/advice_entity.dart';
import '../failures/failures.dart';

/// Vertrag für die lokale Favoriten-Verwaltung.
///
/// Lebt in der Domain — kennt weder SharedPreferences noch JSON.
abstract class FavoritesRepository {
  /// Gibt alle gespeicherten Favoriten zurück.
  Future<Either<Failure, List<AdviceEntity>>> getFavorites();

  /// Speichert einen Advice als Favorit. Gibt den aktualisierten
  /// Favoriten-Bestand zurück.
  Future<Either<Failure, List<AdviceEntity>>> saveFavorite(AdviceEntity advice);

  /// Entfernt einen Favorit anhand seiner ID. Gibt den aktualisierten
  /// Bestand zurück.
  Future<Either<Failure, List<AdviceEntity>>> removeFavorite(String id);

  /// Prüft, ob ein Advice mit [id] bereits Favorit ist.
  Future<Either<Failure, bool>> isFavorite(String id);
}
