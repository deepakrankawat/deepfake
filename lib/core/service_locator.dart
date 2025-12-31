import 'package:get_it/get_it.dart';
import 'package:myapp/features/detection/data/datasources/deepfake_local_data_source.dart';
import 'package:myapp/features/detection/data/datasources/deepfake_remote_data_source.dart';
import 'package:myapp/features/detection/data/repositories/deepfake_repository_impl.dart';
import 'package:myapp/features/detection/data/services/deepfake_inference_service.dart';
import 'package:myapp/features/detection/domain/repositories/deepfake_repository.dart';
import 'package:myapp/features/detection/domain/usecases/detect_deepfake.dart';

final getIt = GetIt.instance;

Future<void> setupServiceLocator() async {
  // Data Sources
  getIt.registerLazySingleton<DeepfakeLocalDataSource>(
    () => DeepfakeLocalDataSourceImpl(),
  );
  getIt.registerLazySingleton<DeepfakeRemoteDataSource>(
    () => DeepfakeRemoteDataSourceImpl(),
  );

  // Services
  getIt.registerLazySingleton<DeepfakeInferenceService>(
    () => DeepfakeInferenceService(localDataSource: getIt()),
  );

  // Repositories
  getIt.registerLazySingleton<DeepfakeRepository>(
    () => DeepfakeRepositoryImpl(
      remoteDataSource: getIt(),
      localDataSource: getIt(),
      inferenceService: getIt(),
    ),
  );

  // Use Cases
  getIt.registerLazySingleton<DetectDeepfake>(
    () => DetectDeepfake(getIt()),
  );
}
