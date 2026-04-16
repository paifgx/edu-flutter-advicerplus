import 'package:fpdart/fpdart.dart';

import '../../domain/entities/advice_entity.dart';
import '../../domain/failures/failures.dart';
import '../../domain/repositories/advice_repository.dart';
import '../datasources/advice_local_data_source.dart';
import '../models/advice_model.dart';

/// Konkrete Implementierung des [AdviceRepository] auf Basis der
/// lokalen DataSource. Übersetzt jede Exception aus dem Data-Layer
/// in eine domänenfreundliche [Failure] und versteckt sie im
/// linken Zweig des [Either].
class AdviceRepositoryImpl implements AdviceRepository {
  const AdviceRepositoryImpl({required this.localDataSource});

  final AdviceLocalDataSource localDataSource;

  @override
  Future<Either<Failure, AdviceEntity>> getRandomAdvice() async {
    try {
      final advice = await localDataSource.getRandomAdvice();
      return Right<Failure, AdviceEntity>(advice);
    } on Exception catch (_) {
      return const Left<Failure, AdviceEntity>(ServerFailure());
    } catch (_) {
      return const Left<Failure, AdviceEntity>(UnexpectedFailure());
    }
  }

  @override
  Future<Either<Failure, List<AdviceEntity>>> getAllAdvices() async {
    try {
      final advices = await localDataSource.getAllAdvices();
      return Right<Failure, List<AdviceEntity>>(advices);
    } on Exception catch (_) {
      return const Left<Failure, List<AdviceEntity>>(CacheFailure());
    } catch (_) {
      return const Left<Failure, List<AdviceEntity>>(UnexpectedFailure());
    }
  }

  @override
  Future<Either<Failure, List<AdviceEntity>>> getRelatedAdvices(
    AdviceEntity center, {
    int limit = 4,
  }) async {
    try {
      // Wir benötigen ein AdviceModel, weil die DataSource damit
      // arbeitet. Die Domain reicht uns nur eine Entity — wir bauen
      // ein Model daraus, ohne neue Felder zu erfinden.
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
    } catch (_) {
      return const Left<Failure, List<AdviceEntity>>(UnexpectedFailure());
    }
  }
}
