import 'package:equatable/equatable.dart';

/// Represents the result of a deepfake detection, including confidence and a boolean indicating if it's fake.
class DetectionResult extends Equatable {
  final double confidence;
  final bool isFake;

  const DetectionResult({
    required this.confidence,
    required this.isFake,
  });

  @override
  List<Object?> get props => [confidence, isFake];
}
