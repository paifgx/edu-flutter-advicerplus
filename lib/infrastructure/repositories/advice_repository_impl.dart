import 'package:fpdart/fpdart.dart';

import '../../domain/entities/advice_entity.dart';
import '../../domain/failures/failures.dart';
import '../../domain/repositories/advice_repository.dart';
import '../datasources/advice_local_data_source.dart';
import '../datasources/advice_remote_data_source.dart';
import '../exceptions/exceptions.dart';
import '../models/advice_model.dart';

/// Konkrete Implementierung des [AdviceRepository].
///
/// Kombiniert eine Remote-Quelle (Advice Slip API via Dio) für den
/// Zufalls-Advice mit der lokalen Quelle für Bibliothek und verwandte
/// Einträge. Jede technische Exception wird an der Schichtgrenze in
/// eine domänenfreundliche [Failure] übersetzt.
class AdviceRepositoryImpl implements AdviceRepository {
  const AdviceRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  final AdviceRemoteDataSource remoteDataSource;
  final AdviceLocalDataSource localDataSource;

  // -------------------------------------------------------------------
  // Remote-Pfad: Zufälliger Advice aus der echten API.
  // -------------------------------------------------------------------

  @override
  Future<Either<Failure, AdviceEntity>> getRandomAdvice() async {
    try {
      final advice = await remoteDataSource.getRandomAdvice();
      return Right<Failure, AdviceEntity>(advice);
    } on ServerException catch (e) {
      return Left<Failure, AdviceEntity>(
        ServerFailure(message: e.message ?? 'Server nicht erreichbar.'),
      );
    } on ParsingException catch (e) {
      return Left<Failure, AdviceEntity>(
        ServerFailure(
          message: e.message ?? 'Serverantwort konnte nicht gelesen werden.',
        ),
      );
    } on Exception catch (_) {
      return const Left<Failure, AdviceEntity>(
        UnexpectedFailure(message: 'Unerwarteter Fehler beim Laden des Advice.'),
      );
    }
  }

  // -------------------------------------------------------------------
  // Lokaler Pfad: Bibliothek und verwandte Advices aus dem Seed-Datensatz.
  // -------------------------------------------------------------------

  @override
  Future<Either<Failure, List<AdviceEntity>>> getAllAdvices() async {
    try {
      final advices = await localDataSource.getAllAdvices();
      return Right<Failure, List<AdviceEntity>>(advices);
    } on Exception catch (_) {
      return const Left<Failure, List<AdviceEntity>>(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, List<AdviceEntity>>> getRelatedAdvices(
    AdviceEntity center, {
    int limit = 4,
  }) async {
    try {
      final centerModel = AdviceModel(
        id: center.id,
        text: center.text,
        source: center.source,
        category: center.category,
      );
      final related = await localDataSource.getRelatedAdvices(
        centerModel,
        limit: limit,
      );
      if (related.isEmpty) {
        return const Left<Failure, List<AdviceEntity>>(
          NotFoundFailure(message: 'Keine ähnlichen Advices gefunden.'),
        );
      }
      return Right<Failure, List<AdviceEntity>>(related);
    } on Exception catch (_) {
      return const Left<Failure, List<AdviceEntity>>(ServerFailure());
    }
  }
}
