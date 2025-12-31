import 'package:equatable/equatable.dart';

// Enum to represent the confidence level of the detection
enum Confidence {
  low,
  medium,
  high,
}

class DeepfakeResult extends Equatable {
  final bool isDeepfake;
  final double confidence;
  final String diagnosis;

  const DeepfakeResult({
    required this.isDeepfake,
    required this.confidence,
    required this.diagnosis,
  });

  @override
  List<Object?> get props => [isDeepfake, confidence, diagnosis];
}
