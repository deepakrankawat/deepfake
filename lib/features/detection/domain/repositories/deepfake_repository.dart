import 'dart:io';

import 'package:myapp/features/detection/domain/entities/deepfake_result.dart';

abstract class DeepfakeRepository {
  Future<DeepfakeResult> detectDeepfake(File mediaFile);
}
