import 'package:equatable/equatable.dart';
import 'package:myapp/features/detection/domain/entities/deepfake_result.dart';

abstract class DeepfakeDetectionState extends Equatable {
  const DeepfakeDetectionState();

  @override
  List<Object> get props => [];
}

class DeepfakeDetectionInitial extends DeepfakeDetectionState {}

class DeepfakeDetectionLoading extends DeepfakeDetectionState {}

class DeepfakeDetectionSuccess extends DeepfakeDetectionState {
  final DeepfakeResult result;

  const DeepfakeDetectionSuccess(this.result);

  @override
  List<Object> get props => [result];
}

class DeepfakeDetectionError extends DeepfakeDetectionState {
  final String message;

  const DeepfakeDetectionError(this.message);

  @override
  List<Object> get props => [message];
}
