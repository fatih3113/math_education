import 'dart:typed_data';

/// Abstract interface for handwriting recognition.
/// Implementation can be swapped between TFLite and Mock.
abstract class HandwritingRecognitionService {
  /// Recognize a handwritten number from image bytes.
  /// Returns the recognized number as a string (may be multi-digit).
  Future<HandwritingResult> recognizeAnswer(Uint8List imageBytes);

  /// Whether the service is ready to use.
  Future<bool> isReady();

  /// Service name for debugging/display.
  String get serviceName;
}

class HandwritingResult {
  final String recognizedText;
  final int? recognizedNumber;
  final double confidence;
  final bool success;
  final String? errorMessage;

  const HandwritingResult({
    required this.recognizedText,
    this.recognizedNumber,
    required this.confidence,
    required this.success,
    this.errorMessage,
  });

  factory HandwritingResult.success({
    required String text,
    required double confidence,
  }) {
    final number = int.tryParse(text.trim());
    return HandwritingResult(
      recognizedText: text.trim(),
      recognizedNumber: number,
      confidence: confidence,
      success: true,
    );
  }

  factory HandwritingResult.failure(String errorMessage) {
    return HandwritingResult(
      recognizedText: '',
      recognizedNumber: null,
      confidence: 0,
      success: false,
      errorMessage: errorMessage,
    );
  }
}

/// Mock implementation for testing and development.
/// Returns a simulated handwriting recognition result.
/// Replace with TFLiteHandwritingService when model is available.
class MockHandwritingRecognitionService implements HandwritingRecognitionService {
  @override
  String get serviceName => 'MockHandwritingRecognition (Development)';

  @override
  Future<bool> isReady() async => true;

  @override
  Future<HandwritingResult> recognizeAnswer(Uint8List imageBytes) async {
    // Simulate processing delay
    await Future.delayed(const Duration(milliseconds: 500));
    
    // In mock mode, we can't actually recognize - return failure
    // to prompt user to use the manual input fallback
    
    // For testing: return mock recognition
    // In production this would be replaced by actual ML inference
    return HandwritingResult.failure(
      'Model ML belum tersedia. Gunakan input manual.',
    );
  }
}

/// TFLite implementation placeholder.
/// Uncomment and implement when TFLite model is available.
/// 
/// To use:
/// 1. Place your .tflite model in assets/models/handwriting_model.tflite
/// 2. Implement the recognition logic below
/// 3. Replace MockHandwritingRecognitionService with TFLiteHandwritingService
///
class TFLiteHandwritingService implements HandwritingRecognitionService {
  bool _isLoaded = false;
  
  // Uncomment when tflite_flutter is properly configured:
  // Interpreter? _interpreter;

  @override
  String get serviceName => 'TFLiteHandwriting';

  @override
  Future<bool> isReady() async {
    try {
      await _loadModel();
      return _isLoaded;
    } catch (_) {
      return false;
    }
  }

  Future<void> _loadModel() async {
    if (_isLoaded) return;
    try {
      // Uncomment when model is available:
      // _interpreter = await Interpreter.fromAsset('assets/models/handwriting_model.tflite');
      _isLoaded = false; // Set true when model loads successfully
    } catch (e) {
      _isLoaded = false;
      rethrow;
    }
  }

  @override
  Future<HandwritingResult> recognizeAnswer(Uint8List imageBytes) async {
    if (!_isLoaded) {
      return HandwritingResult.failure('Model belum dimuat.');
    }
    // TODO: Implement TFLite inference
    // 1. Preprocess imageBytes to 28x28 grayscale (MNIST format)
    // 2. Run inference
    // 3. Parse output tensor
    // 4. Return recognized digit
    return HandwritingResult.failure('TFLite model tidak tersedia.');
  }
}

/// Factory to get the appropriate service based on availability.
class HandwritingServiceFactory {
  static HandwritingRecognitionService create() {
    // Try TFLite first, fall back to mock
    // When TFLite model is available, switch to TFLiteHandwritingService
    return MockHandwritingRecognitionService();
  }
}
