import 'dart:io';

import 'package:myapp/features/detection/data/datasources/on_device_inference_service.dart';
import 'package:myapp/features/detection/domain/entities/deepfake_result.dart';

abstract class DeepfakeLocalDataSource {
  Future<DeepfakeResult> detectDeepfake(File mediaFile);
}

class DeepfakeLocalDataSourceImpl implements DeepfakeLocalDataSource {
  @override
  Future<DeepfakeResult> detectDeepfake(File mediaFile) async {
    final result = await OnDeviceInferenceService.analyze(mediaFile.path);
    return result ??
        const DeepfakeResult(
          isDeepfake: false,
          confidence: 0,
          diagnosis: 'Failed to analyze the media file.',
        );
  }
}
