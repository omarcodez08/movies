import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:movies/UI/main_layout/home/cubit/home_cubit.dart';
import 'package:movies/core/remote/network/api_manager.dart';
import 'di.config.dart';

final getIt = GetIt.instance;

@InjectableInit(
  initializerName: 'init',
  preferRelativeImports: true,
  asExtension: true,
)
void configureDependencies() {
  getIt.init();

  if (!getIt.isRegistered<ApiManager>()) {
    getIt.registerLazySingleton<ApiManager>(() => ApiManager());
  }
  if (!getIt.isRegistered<HomeCubit>()) {
    getIt.registerFactory<HomeCubit>(() => HomeCubit(getIt<ApiManager>()));
  }
}