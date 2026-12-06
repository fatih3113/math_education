# Handwriting Recognition Model Placeholder

This directory contains the TFLite model for handwriting/digit recognition.

## Current Status
The app uses **MockHandwritingRecognitionService** by default with a manual numeric keyboard input fallback.

## To Use a Real Model

1. Download or train a handwritten digit recognition model (MNIST-based or similar)
2. Export it as `handwriting_model.tflite`
3. Place it in this directory: `assets/models/handwriting_model.tflite`
4. Update `pubspec.yaml` to include the model asset (already configured)
5. In `lib/features/handwriting/handwriting_service.dart`:
   - Change `HandwritingServiceFactory.create()` to return `TFLiteHandwritingService()`
   - Implement the TFLite inference in `TFLiteHandwritingService.recognizeAnswer()`

## Recommended Models

- **MNIST CNN model**: Best for single digit recognition
  - Input: 28×28 grayscale image
  - Output: 10-class softmax (digits 0-9)
  
- **Multi-digit model**: For numbers like 12, 24, 100
  - Consider CRNN or CTUP approach
  - Or segment individual digits and combine

## Resources

- TensorFlow Lite Flutter: https://pub.dev/packages/tflite_flutter
- MNIST model: https://www.tensorflow.org/datasets/catalog/mnist
- Flutter TFLite examples: https://github.com/tensorflow/flutter-tflite

## Current Fallback

When ML model is unavailable, the app shows:
> "Angkanya belum terbaca 😅 Coba tulis angka lebih besar dan jelas."

And offers a manual numeric input field as alternative.
