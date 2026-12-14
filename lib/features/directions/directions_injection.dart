import 'package:get_it/get_it.dart';
import 'package:hetta/features/directions/data/datasources/osrm_directions_datasource.dart';
import 'package:hetta/features/directions/data/repositories/directions_repository_impl.dart';
import 'package:hetta/features/directions/domain/repositories/directions_repository.dart';
import 'package:hetta/features/directions/domain/usecases/get_road_route_usecase.dart';

void registerDirectionsFeature(GetIt getIt) {
  getIt
    ..registerLazySingleton<DirectionsDataSource>(OsrmDirectionsDataSource.new)
    // A factory: each map keeps its own last route.
    ..registerFactory<DirectionsRepository>(
      () => DirectionsRepositoryImpl(getIt<DirectionsDataSource>()),
    )
    ..registerFactory(() => GetRoadRouteUseCase(getIt<DirectionsRepository>()));
}
