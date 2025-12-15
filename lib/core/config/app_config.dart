class AppConfig {
  const AppConfig._();

  /// Minimum confidence (0.0 - 1.0) required to accept a prediction.
  /// If the model's top class confidence is below this, we treat it as
  /// "no known farm animal detected" and block the output.
  /// Increased from 0.6 to 0.75 for higher accuracy and reduced false positives
  static double minConfidenceToAccept = 0.75;

  /// Minimum confidence gap between top two predictions to ensure reliable classification
  /// This helps prevent misclassification when the model is uncertain
  static double minConfidenceGap = 0.15;

  /// Frame skip interval for real-time detection (process every Nth frame)
  /// Reduced from 3 to 2 for more responsive detection while maintaining performance
  static int frameSkipInterval = 2;

  /// Smoothing factor for real-time confidence scores
  /// Increased from 0.3 to 0.4 for more stable predictions
  static double smoothingFactor = 0.4;
}
