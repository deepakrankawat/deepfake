import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:myapp/features/detection/presentation/providers/deepfake_detection_provider.dart';
import 'package:myapp/features/detection/presentation/providers/deepfake_detection_state.dart';
import 'dart:io';

import 'package:myapp/features/detection/presentation/widgets/result_card.dart';

class DeepfakeDetectionPage extends ConsumerWidget {
  const DeepfakeDetectionPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(deepfakeDetectionProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Deepfake Detection'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (state is DeepfakeDetectionInitial)
              const Text('Select a video to start'),
            if (state is DeepfakeDetectionLoading)
              const CircularProgressIndicator(),
            if (state is DeepfakeDetectionSuccess)
              ResultCard(result: state.result),
            if (state is DeepfakeDetectionError)
              Text('Error: ${state.message}'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final picker = ImagePicker();
          final pickedFile = await picker.pickVideo(source: ImageSource.gallery);
          if (pickedFile != null) {
            ref.read(deepfakeDetectionProvider.notifier).detectDeepfake(File(pickedFile.path));
          }
        },
        child: const Icon(Icons.video_library),
      ),
    );
  }
}
