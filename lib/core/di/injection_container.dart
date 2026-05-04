import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talker_flutter/talker_flutter.dart';

import '../../app/locale/locale_cubit.dart';
import '../../app/theme/theme_cubit.dart';
import '../../config/router/router.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/cart_repository.dart';
import '../../domain/repositories/products_repository.dart';
import '../../domain/usecases/auth/get_current_user_usecase.dart';
import '../../domain/usecases/auth/logout_usecase.dart';
import '../../domain/usecases/auth/send_otp_usecase.dart';
import '../../domain/usecases/auth/verify_otp_usecase.dart';
import '../../domain/usecases/cart/add_to_cart_usecase.dart';
import '../../domain/usecases/cart/clear_cart_usecase.dart';
import '../../domain/usecases/cart/get_cart_usecase.dart';
import '../../domain/usecases/cart/remove_from_cart_usecase.dart';
import '../../domain/usecases/cart/update_quantity_usecase.dart';
import '../../domain/usecases/products/get_categories_usecase.dart';
import '../../domain/usecases/products/get_product_by_id_usecase.dart';
import '../../domain/usecases/products/get_products_usecase.dart';
import '../../domain/usecases/products/search_products_usecase.dart';
import '../../features/data/data_sources/local/cart_dao.dart';
import '../../features/data/data_sources/local/products_dao.dart';
import '../../features/data/data_sources/remote/auth_api_service.dart';
import '../../features/data/data_sources/remote/products_api_service.dart';
import '../../features/data/repositories/auth_repository_impl.dart';
import '../../features/data/repositories/cart_repository_impl.dart';
import '../../features/data/repositories/products_repository_impl.dart';
import '../../features/presentation/bloc/auth/auth_bloc.dart';
import '../../features/presentation/bloc/cart/cart_bloc.dart';
import '../../features/presentation/bloc/login/login_bloc.dart';
import '../../features/presentation/bloc/product_detail/product_detail_bloc.dart';
import '../../features/presentation/bloc/products/products_bloc.dart';
import '../../features/presentation/bloc/search/search_bloc.dart';
import '../database/app_database.dart';
import '../network/dio_client.dart';
import '../network/interceptors/session_interceptor.dart';
import '../services/connectivity_service.dart';
import '../services/language_service.dart';
import '../services/token_service.dart';

final sl = GetIt.instance;

Future<void> initializeDependencies({required SharedPreferences prefs}) async {
  // Logging
  sl.registerSingleton<Talker>(TalkerFlutter.init());

  // Local storage
  sl.registerSingleton<SharedPreferences>(prefs);
  sl.registerSingleton<FlutterSecureStorage>(const FlutterSecureStorage());

  // Database
  await AppDatabase.instance.open();
  sl.registerSingleton<AppDatabase>(AppDatabase.instance);

  // Services
  sl.registerSingleton<LanguageService>(LanguageService(sl()));
  final connectivity = ConnectivityService();
  await connectivity.init();
  sl.registerSingleton<ConnectivityService>(connectivity);

  final tokenService = TokenService(sl());
  await tokenService.init();
  sl.registerSingleton<TokenService>(tokenService);

  sl.registerSingleton<SessionInterceptor>(SessionInterceptor(sl()));

  // Networking
  sl.registerSingleton(
    DioClient.create(
      tokenService: sl(),
      languageService: sl(),
      sessionInterceptor: sl(),
      talker: sl(),
    ),
  );
  sl.registerSingleton<AuthApiService>(AuthApiService(sl()));
  sl.registerSingleton<ProductsApiService>(ProductsApiService(sl()));

  // Local data sources
  sl.registerSingleton<ProductsDao>(ProductsDao(sl()));
  sl.registerSingleton<CartDao>(CartDao(sl()));

  // Repositories
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(sl(), sl()),
  );
  sl.registerLazySingleton<ProductsRepository>(
    () => ProductsRepositoryImpl(sl(), sl(), sl()),
  );
  sl.registerLazySingleton<CartRepository>(() => CartRepositoryImpl(sl()));

  // Use cases — auth
  sl.registerLazySingleton(() => SendOtpUseCase(sl()));
  sl.registerLazySingleton(() => VerifyOtpUseCase(sl()));
  sl.registerLazySingleton(() => GetCurrentUserUseCase(sl()));
  sl.registerLazySingleton(() => LogoutUseCase(sl()));

  // Use cases — products
  sl.registerLazySingleton(() => GetProductsUseCase(sl()));
  sl.registerLazySingleton(() => GetProductByIdUseCase(sl()));
  sl.registerLazySingleton(() => SearchProductsUseCase(sl()));
  sl.registerLazySingleton(() => GetCategoriesUseCase(sl()));

  // Use cases — cart
  sl.registerLazySingleton(() => GetCartUseCase(sl()));
  sl.registerLazySingleton(() => AddToCartUseCase(sl()));
  sl.registerLazySingleton(() => UpdateQuantityUseCase(sl()));
  sl.registerLazySingleton(() => RemoveFromCartUseCase(sl()));
  sl.registerLazySingleton(() => ClearCartUseCase(sl()));

  // App-level cubits / blocs
  sl.registerSingleton<ThemeCubit>(ThemeCubit(sl()));
  sl.registerSingleton<LocaleCubit>(LocaleCubit(sl()));
  sl.registerSingleton<AuthBloc>(
    AuthBloc(
      getCurrentUser: sl(),
      logout: sl(),
      tokenService: sl(),
      sessionInterceptor: sl(),
    ),
  );
  sl.registerSingleton<CartBloc>(
    CartBloc(
      getCart: sl(),
      addToCart: sl(),
      updateQuantity: sl(),
      removeFromCart: sl(),
      clearCart: sl(),
    ),
  );

  sl.registerSingleton<AppRouter>(AppRouter());

  // Per-screen blocs
  sl.registerFactory<LoginBloc>(() => LoginBloc(sl(), sl()));
  sl.registerFactory<ProductsBloc>(() => ProductsBloc(sl()));
  sl.registerFactory<ProductDetailBloc>(() => ProductDetailBloc(sl()));
  sl.registerFactory<SearchBloc>(() => SearchBloc(sl()));
}
