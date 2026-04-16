import 'package:get_it/get_it.dart';

import 'application/pages/detail/bloc/detail_bloc.dart';
import 'application/pages/home/bloc/advice_bloc.dart';
import 'application/pages/library/bloc/library_bloc.dart';
import 'application/theme/theme_bloc.dart';
import 'domain/repositories/advice_repository.dart';
import 'domain/usecases/get_all_advices.dart';
import 'domain/usecases/get_random_advice.dart';
import 'domain/usecases/get_related_advices.dart';
import 'domain/usecases/search_advices.dart';
import 'infrastructure/datasources/advice_local_data_source.dart';
import 'infrastructure/repositories/advice_repository_impl.dart';

/// Service Locator (Composition Root).
///
/// `sl` ist die einzige Stelle, an der Klassen "auf magische Art"
/// erscheinen. Überall sonst läuft Konstruktor-Injektion.
final GetIt sl = GetIt.instance;

void init() {
  // ---------------------------------------------------------------------
  // Presentation
  // ---------------------------------------------------------------------
  // BLoCs, die Page-State halten, müssen Factory sein,
  // damit jede Page-Instanz einen frischen Container bekommt.
  sl.registerFactory<AdviceBloc>(
    () => AdviceBloc(getRandomAdvice: sl()),
  );
  sl.registerFactory<LibraryBloc>(
    () => LibraryBloc(
      getAllAdvices: sl(),
      searchAdvices: sl(),
    ),
  );
  sl.registerFactory<DetailBloc>(
    () => DetailBloc(getRelatedAdvices: sl()),
  );

  // Theme lebt App-weit — exakt eine Instanz für die ganze Lebensdauer.
  sl.registerLazySingleton<ThemeBloc>(() => ThemeBloc());

  // ---------------------------------------------------------------------
  // Domain — UseCases haben keinen State, ein LazySingleton reicht.
  // ---------------------------------------------------------------------
  sl.registerLazySingleton<GetRandomAdvice>(
    () => GetRandomAdvice(repository: sl()),
  );
  sl.registerLazySingleton<GetAllAdvices>(
    () => GetAllAdvices(repository: sl()),
  );
  sl.registerLazySingleton<GetRelatedAdvices>(
    () => GetRelatedAdvices(repository: sl()),
  );
  sl.registerLazySingleton<SearchAdvices>(
    () => SearchAdvices(repository: sl()),
  );

  // ---------------------------------------------------------------------
  // Data — explizite Interface-Registrierung, damit Domain die Impl
  // nie zu Gesicht bekommt.
  // ---------------------------------------------------------------------
  sl.registerLazySingleton<AdviceRepository>(
    () => AdviceRepositoryImpl(localDataSource: sl()),
  );
  sl.registerLazySingleton<AdviceLocalDataSource>(
    () => AdviceLocalDataSourceImpl(),
  );
}
