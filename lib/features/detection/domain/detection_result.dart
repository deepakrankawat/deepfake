class DetectionResult {
  final double confidence;
  final bool isFake;
  final String label;

  DetectionResult({
    required this.confidence,
    required this.isFake,
    required this.label,
  });
}
