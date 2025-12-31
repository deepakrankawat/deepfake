import 'dart:io';
import 'package:ffmpeg_kit_flutter_new_https/ffmpeg_kit.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:image/image.dart' as img;
import 'package:myapp/core/utils/isolate_utils.dart';
import 'package:myapp/features/detection/domain/entities/deepfake_result.dart';
import 'package:path_provider/path_provider.dart';
import 'package:tflite_flutter/tflite_flutter.dart';

class OnDeviceInferenceService {
  static const String _modelFile = 'assets/models/mobilenet_v2.tflite';
  static const int inputSize = 224;
  static const int framesToExtract = 15;

  static Future<DeepfakeResult?> analyze(String videoPath) async {
    final result = await IsolateUtils.runInIsolate(
      _isolateEntry,
      videoPath,
    );
    return result;
  }

  static Future<DeepfakeResult> _isolateEntry(String videoPath) async {
    final tempDir = await getTemporaryDirectory();
    final outputDir = '${tempDir.path}/frames';
    await Directory(outputDir).create(recursive: true);

    try {
      final session = await FFmpegKit.execute(
          '-i $videoPath -vf "fps=1" $outputDir/frame-%03d.png');
      final returnCode = await session.getReturnCode();

      if (!returnCode!.isValueSuccess()) {
        return const DeepfakeResult(
          isDeepfake: false,
          confidence: 0,
          diagnosis: 'Failed to extract frames from the video.',
        );
      }

      final interpreter = await Interpreter.fromAsset(_modelFile);
      final faceDetector = FaceDetector(options: FaceDetectorOptions());
      final frameFiles = Directory(outputDir)
          .listSync()
          .where((e) => e.path.endsWith('.png'))
          .take(framesToExtract)
          .toList();

      List<double> confidences = [];
      for (var frameFile in frameFiles) {
        final inputImage = InputImage.fromFilePath(frameFile.path);
        final faces = await faceDetector.processImage(inputImage);

        if (faces.isNotEmpty) {
          final face = faces.first;
          final imageBytes = await (frameFile as File).readAsBytes();
          final image = img.decodeImage(imageBytes);

          if (image != null) {
            final croppedFace = img.copyCrop(
              image,
              x: face.boundingBox.left.toInt(),
              y: face.boundingBox.top.toInt(),
              width: face.boundingBox.width.toInt(),
              height: face.boundingBox.height.toInt(),
            );
            final resizedFace =
                img.copyResize(croppedFace, width: inputSize, height: inputSize);
            final input = _preProcess(resizedFace);
            final output = List.filled(1, 0.0).reshape([1, 1]);
            interpreter.run(input, output);
            confidences.add(output[0][0]);
          }
        }
      }

      interpreter.close();
      faceDetector.close();

      if (confidences.isEmpty) {
        return const DeepfakeResult(
          isDeepfake: false,
          confidence: 0,
          diagnosis: 'No faces detected in the video.',
        );
      }

      final avgConfidence =
          confidences.reduce((a, b) => a + b) / confidences.length;
      return DeepfakeResult(
        isDeepfake: avgConfidence > 0.5,
        confidence: avgConfidence,
        diagnosis: _getDiagnosis(avgConfidence),
      );
    } catch (e) {
      return DeepfakeResult(
        isDeepfake: false,
        confidence: 0,
        diagnosis: 'An error occurred during analysis: ${e.toString()}',
      );
    } finally {
      await Directory(outputDir).delete(recursive: true);
    }
  }

  static List<List<List<List<num>>>> _preProcess(img.Image image) {
    final imageMatrix = List.generate(
      image.height,
      (y) => List.generate(
        image.width,
        (x) {
          final pixel = image.getPixel(x, y);
          return [pixel.rNormalized, pixel.gNormalized, pixel.bNormalized];
        },
      ),
    );
    return [imageMatrix];
  }

  static String _getDiagnosis(double confidence) {
    if (confidence > 0.75) {
      return 'High confidence of being a deepfake.';
    } else if (confidence > 0.5) {
      return 'Medium confidence of being a deepfake.';
    } else {
      return 'Low confidence of being a deepfake.';
    }
  }
}