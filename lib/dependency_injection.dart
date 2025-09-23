import 'package:get_it/get_it.dart';

import 'core/location_service.dart';
import 'features/map/cubit/map_cubit.dart';
import 'features/map/data/map_repo.dart';

final getIt = GetIt.instance;

Future<void> setupGetIt() async {
  // Services
  getIt.registerLazySingleton<LocationService>(() => LocationService());
  
  // Repositories
  getIt.registerLazySingleton<MapRepo>(() => MapRepo()); // It will use Firestore later

  // Cubits
  getIt.registerFactory<MapCubit>(() => MapCubit(getIt(), getIt()));
}