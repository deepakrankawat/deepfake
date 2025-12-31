import 'dart:io';

import 'package:myapp/core/usecases/usecase.dart';
import 'package:myapp/features/detection/domain/entities/deepfake_result.dart';
import 'package:myapp/features/detection/domain/repositories/deepfake_repository.dart';

class DetectDeepfake implements UseCase<DeepfakeResult, File> {
  final DeepfakeRepository repository;

  DetectDeepfake(this.repository);

  @override
  Future<DeepfakeResult> call(File params) async {
    return await repository.detectDeepfake(params);
  }
}
