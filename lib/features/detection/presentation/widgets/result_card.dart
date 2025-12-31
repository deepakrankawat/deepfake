import 'package:flutter/material.dart';
import 'package:myapp/features/detection/domain/entities/deepfake_result.dart';

class ResultCard extends StatelessWidget {
  final DeepfakeResult result;

  const ResultCard({super.key, required this.result});

  Color _getRiskColor(double confidence) {
    if (confidence > 0.75) {
      return Colors.red;
    } else if (confidence > 0.5) {
      return Colors.orange;
    } else {
      return Colors.green;
    }
  }

  String _getRiskLevel(double confidence) {
    if (confidence > 0.75) {
      return 'High';
    } else if (confidence > 0.5) {
      return 'Medium';
    } else {
      return 'Low';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 5,
      margin: const EdgeInsets.all(20),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Text(
              result.isDeepfake ? 'DEEPFAKE DETECTED' : 'REAL',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: result.isDeepfake ? Colors.redAccent : Colors.greenAccent,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Confidence: ${(result.confidence * 100).toStringAsFixed(2)}%',
              style: const TextStyle(fontSize: 20),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Risk Level: ',
                  style: TextStyle(fontSize: 20),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: _getRiskColor(result.confidence),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    _getRiskLevel(result.confidence),
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(top: 20.0),
              child: Text(
                result.diagnosis,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, fontStyle: FontStyle.italic),
              ),
            )
          ],
        ),
      ),
    );
  }
}
