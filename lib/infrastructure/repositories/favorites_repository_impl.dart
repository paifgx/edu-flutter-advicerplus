import 'package:fpdart/fpdart.dart';

import '../../domain/entities/advice_entity.dart';
import '../../domain/failures/failures.dart';
import '../../domain/repositories/favorites_repository.dart';
import '../datasources/favorites_local_data_source.dart';
import '../models/advice_model.dart';

/// Konkrete Implementierung des [FavoritesRepository].
///
/// Übersetzt Exceptions aus der DataSource in [CacheFailure]-Objekte.
class FavoritesRepositoryImpl implements FavoritesRepository {
  const FavoritesRepositoryImpl({required this.localDataSource});

  final FavoritesLocalDataSource localDataSource;

  @override
  Future<Either<Failure, List<AdviceEntity>>> getFavorites() async {
    try {
      final favorites = await localDataSource.getAll();
      return Right<Failure, List<AdviceEntity>>(favorites);
    } on Exception catch (e) {
      return Left<Failure, List<AdviceEntity>>(
        CacheFailure(message: 'Favoriten konnten nicht geladen werden: $e'),
      );
    }
  }

  @override
  Future<Either<Failure, List<AdviceEntity>>> saveFavorite(
    AdviceEntity advice,
  ) async {
    try {
      final model = AdviceModel(
        id: advice.id,
        text: advice.text,
        source: advice.source,
        category: advice.category,
      );
      final updated = await localDataSource.save(model);
      return Right<Failure, List<AdviceEntity>>(updated);
    } on Exception catch (e) {
      return Left<Failure, List<AdviceEntity>>(
        CacheFailure(message: 'Favorit konnte nicht gespeichert werden: $e'),
      );
    }
  }

  @override
  Future<Either<Failure, List<AdviceEntity>>> removeFavorite(String id) async {
    try {
      final updated = await localDataSource.remove(id);
      return Right<Failure, List<AdviceEntity>>(updated);
    } on Exception catch (e) {
      return Left<Failure, List<AdviceEntity>>(
        CacheFailure(message: 'Favorit konnte nicht entfernt werden: $e'),
      );
    }
  }

  @override
  Future<Either<Failure, bool>> isFavorite(String id) async {
    try {
      final result = await localDataSource.contains(id);
      return Right<Failure, bool>(result);
    } on Exception catch (e) {
      return Left<Failure, bool>(
        CacheFailure(message: 'Favoritenstatus konnte nicht geprüft werden: $e'),
      );
    }
  }
}
