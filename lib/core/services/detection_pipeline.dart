import 'dart:async';

import 'package:camera/camera.dart';

import '../../core/config/app_config.dart';
import 'jersey_classifier_service.dart';

class DetectionOutput {
  DetectionOutput({
    required this.label,
    required this.index,
    required this.confidence,
    required this.scores,
  });

  final String label;
  final int index;
  final double confidence; // 0.0 - 1.0
  final List<double> scores;
}

class DetectionPipeline {
  DetectionPipeline({
    JerseyClassifierService? classifier,
    int frameSkipInterval = 3,
    double smoothingFactor = 0.3,
  })  : _classifier = classifier ?? JerseyClassifierService.instance,
        _frameSkipInterval = frameSkipInterval,
        _smoothingFactor = smoothingFactor;

  final JerseyClassifierService _classifier;
  final int _frameSkipInterval;
  final double _smoothingFactor;

  CameraController? _controller;
  StreamController<DetectionOutput>? _streamController;
  List<double>? _smoothedScores;
  int _frameSkipCount = 0;
  bool _isRunning = false;

  Stream<DetectionOutput> start(CameraController controller) {
    _controller = controller;
    _streamController?.close();
    _streamController = StreamController<DetectionOutput>.broadcast();
    _isRunning = true;

    controller.startImageStream((CameraImage image) {
      if (!_isRunning) return;

      _frameSkipCount++;
      if (_frameSkipCount < _frameSkipInterval) return;
      _frameSkipCount = 0;

      final result = _classifier.classifyCameraImage(image);
      if (result == null) return;

      final scores = result.scores;

      if (_smoothedScores == null || _smoothedScores!.length != scores.length) {
        _smoothedScores = List<double>.from(scores);
      } else {
        for (int i = 0; i < scores.length; i++) {
          _smoothedScores![i] = _smoothingFactor * scores[i] +
              (1 - _smoothingFactor) * _smoothedScores![i];
        }
      }

      final smoothed = _smoothedScores!;

      int topIndex = 0;
      double topScore = smoothed[0];
      for (int i = 1; i < smoothed.length; i++) {
        if (smoothed[i] > topScore) {
          topScore = smoothed[i];
          topIndex = i;
        }
      }

      if (topScore < AppConfig.minConfidenceToAccept) return;

      final labels = _classifier.labels;
      final displayLabel = topIndex < labels.length
          ? _classifier.cleanLabel(labels[topIndex])
          : 'Unknown';

      _streamController!.add(DetectionOutput(
        label: displayLabel,
        index: topIndex,
        confidence: topScore,
        scores: smoothed,
      ));
    });

    return _streamController!.stream;
  }

  Future<void> stop() async {
    _isRunning = false;
    _smoothedScores = null;
    if (_controller != null && _controller!.value.isStreamingImages) {
      try {
        await _controller!.stopImageStream();
      } catch (_) {}
    }
    await _streamController?.close();
    _streamController = null;
  }
}
