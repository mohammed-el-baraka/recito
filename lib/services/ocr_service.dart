import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

/// On-device OCR wrapper powered by Google ML Kit Text Recognition.
class OcrService {
  const OcrService();

  /// Recognizes text from a local image file at [imagePath] completely offline.
  Future<String> recognizeTextFromFile(String imagePath) async {
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final inputImage = InputImage.fromFilePath(imagePath);
      final recognizedText = await recognizer.processImage(inputImage);
      return recognizedText.text;
    } finally {
      await recognizer.close();
    }
  }
}
