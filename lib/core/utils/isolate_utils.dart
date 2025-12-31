import 'dart:async';
import 'dart:isolate';

/// A utility class for running functions in a separate isolate.
/// This is useful for offloading CPU-intensive tasks from the main UI thread.
class IsolateUtils {
  /// A descriptive name for the isolate, used for debugging purposes.
  static const String _debugName = 'DeepfakeInferenceIsolate';

  /// Runs the given [function] in a new isolate with the specified [argument].
  ///
  /// Returns a `Future` that completes with the value returned by the function.
  static Future<R> runInIsolate<A, R>(
    FutureOr<R> Function(A) function,
    A argument,
  ) async {
    final receivePort = ReceivePort();
    final isolate = await Isolate.spawn(
      _isolateEntry,
      [receivePort.sendPort, function, argument],
      debugName: _debugName,
      errorsAreFatal: true, // Recommended for easier debugging
    );

    final completer = Completer<R>();
    receivePort.listen((message) {
      if (message is R) {
        completer.complete(message);
      } else if (message is Exception) {
        completer.completeError(message);
      } else {
        completer.completeError(Exception('Isolate returned an unexpected message: $message'));
      }
      receivePort.close();
      isolate.kill();
    });

    return completer.future;
  }

  /// The entry point for the new isolate.
  static void _isolateEntry<A, R>(List<dynamic> args) async {
    final sendPort = args[0] as SendPort;
    final function = args[1] as FutureOr<R> Function(A);
    final argument = args[2] as A;

    try {
      final result = await function(argument);
      sendPort.send(result);
    } catch (e) {
      sendPort.send(e is Exception ? e : Exception(e.toString()));
    }
  }
}
