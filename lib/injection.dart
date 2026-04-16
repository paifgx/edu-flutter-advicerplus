import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'application/favorites/favorites_bloc.dart';
import 'application/pages/detail/bloc/detail_bloc.dart';
import 'application/pages/form_demo/bloc/form_demo_bloc.dart';
import 'application/pages/home/bloc/advice_bloc.dart';
import 'application/pages/library/bloc/library_bloc.dart';
import 'application/theme/theme_bloc.dart';
import 'domain/repositories/advice_repository.dart';
import 'domain/repositories/favorites_repository.dart';
import 'domain/usecases/get_all_advices.dart';
import 'domain/usecases/get_favorites.dart';
import 'domain/usecases/get_random_advice.dart';
import 'domain/usecases/get_related_advices.dart';
import 'domain/usecases/remove_favorite.dart';
import 'domain/usecases/save_favorite.dart';
import 'domain/usecases/search_advices.dart';
import 'infrastructure/datasources/advice_local_data_source.dart';
import 'infrastructure/datasources/advice_remote_data_source.dart';
import 'infrastructure/datasources/fake_exchange_service.dart';
import 'infrastructure/datasources/favorites_local_data_source.dart';
import 'infrastructure/repositories/advice_repository_impl.dart';
import 'infrastructure/repositories/favorites_repository_impl.dart';

/// Service Locator (Composition Root).
///
/// `sl` ist die einzige Stelle, an der Klassen "auf magische Art"
/// erscheinen. Überall sonst läuft Konstruktor-Injektion.
final GetIt sl = GetIt.instance;

/// Async, weil SharedPreferences.getInstance() ein Future ist.
Future<void> init() async {
  // ---------------------------------------------------------------------
  // Externe Abhängigkeiten (zuerst, weil andere darauf aufbauen)
  // ---------------------------------------------------------------------
  sl.registerLazySingleton<Dio>(
    () => Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
      ),
    ),
  );

  final prefs = await SharedPreferences.getInstance();
  sl.registerLazySingleton<SharedPreferences>(() => prefs);

  // ---------------------------------------------------------------------
  // Presentation
  // ---------------------------------------------------------------------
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
  sl.registerFactory<FormDemoBloc>(
    () => FormDemoBloc(exchangeService: sl()),
  );

  sl.registerLazySingleton<ThemeBloc>(() => ThemeBloc());

  // FavoritesBloc als LazySingleton — App-weit geteilt, damit alle
  // Screens denselben Favoriten-State sehen.
  sl.registerLazySingleton<FavoritesBloc>(
    () => FavoritesBloc(
      getFavorites: sl(),
      saveFavorite: sl(),
      removeFavorite: sl(),
    ),
  );

  // ---------------------------------------------------------------------
  // Domain — UseCases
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
  sl.registerLazySingleton<GetFavorites>(
    () => GetFavorites(repository: sl()),
  );
  sl.registerLazySingleton<SaveFavorite>(
    () => SaveFavorite(repository: sl()),
  );
  sl.registerLazySingleton<RemoveFavorite>(
    () => RemoveFavorite(repository: sl()),
  );

  // ---------------------------------------------------------------------
  // Data — explizite Interface-Registrierung
  // ---------------------------------------------------------------------
  sl.registerLazySingleton<AdviceRepository>(
    () => AdviceRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
    ),
  );
  sl.registerLazySingleton<FavoritesRepository>(
    () => FavoritesRepositoryImpl(localDataSource: sl()),
  );

  sl.registerLazySingleton<FakeExchangeService>(
    () => FakeExchangeService(),
  );
  sl.registerLazySingleton<AdviceRemoteDataSource>(
    () => AdviceRemoteDataSourceImpl(client: sl()),
  );
  sl.registerLazySingleton<AdviceLocalDataSource>(
    () => AdviceLocalDataSourceImpl(),
  );
  sl.registerLazySingleton<FavoritesLocalDataSource>(
    () => FavoritesLocalDataSourceImpl(prefs: sl()),
  );
}
