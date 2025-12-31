import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:myapp/core/service_locator.dart';
import 'package:myapp/features/detection/domain/usecases/detect_deepfake.dart';

import 'deepfake_detection_state.dart';

// Updated provider to correctly use the service locator
final deepfakeDetectionProvider = StateNotifierProvider<DeepfakeDetectionNotifier, DeepfakeDetectionState>((ref) {
  // Access the DetectDeepfake use case from the GetIt service locator
  final detectDeepfake = getIt<DetectDeepfake>();
  return DeepfakeDetectionNotifier(detectDeepfake);
});

class DeepfakeDetectionNotifier extends StateNotifier<DeepfakeDetectionState> {
  final DetectDeepfake _detectDeepfake;

  DeepfakeDetectionNotifier(this._detectDeepfake) : super(DeepfakeDetectionInitial());

  Future<void> detectDeepfake(File mediaFile) async {
    state = DeepfakeDetectionLoading();
    try {
      final result = await _detectDeepfake.call(mediaFile);
      state = DeepfakeDetectionSuccess(result);
    } catch (e) {
      state = DeepfakeDetectionError(e.toString());
    }
  }
}
