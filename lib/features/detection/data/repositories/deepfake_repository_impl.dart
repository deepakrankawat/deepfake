import 'dart:io';

import 'package:myapp/features/detection/data/datasources/deepfake_local_data_source.dart';
import 'package:myapp/features/detection/data/datasources/deepfake_remote_data_source.dart';
import 'package:myapp/features/detection/data/services/deepfake_inference_service.dart';
import 'package:myapp/features/detection/domain/entities/deepfake_result.dart';
import 'package:myapp/features/detection/domain/repositories/deepfake_repository.dart';

class DeepfakeRepositoryImpl implements DeepfakeRepository {
  final DeepfakeRemoteDataSource remoteDataSource;
  final DeepfakeLocalDataSource localDataSource;
  final DeepfakeInferenceService inferenceService; // Add this line

  DeepfakeRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.inferenceService, // Add this line
  });

  @override
  Future<DeepfakeResult> detectDeepfake(File mediaFile) async {
    // For this example, we'll primarily use the local data source (on-device inference).
    // A real-world app might have logic to decide whether to use local or remote detection.
    try {
      final result = await localDataSource.detectDeepfake(mediaFile);
      // You could potentially fall back to the remote data source if local detection fails
      return result;
    } catch (e) {
      // As a fallback, or for certain conditions, you might use the remote data source.
      return await remoteDataSource.detectDeepfake(mediaFile);
    }
  }
}
