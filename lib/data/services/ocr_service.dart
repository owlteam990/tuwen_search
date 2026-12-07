import 'dart:io';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class OcrService {
  TextRecognizer? _chinese;
  TextRecognizer? _latin;

  TextRecognizer get _chineseEngine =>
      _chinese ??= TextRecognizer(script: TextRecognitionScript.chinese);

  TextRecognizer get _latinEngine =>
      _latin ??= TextRecognizer(script: TextRecognitionScript.latin);

  Future<String> recognizeFile(File file) async {
    final input = InputImage.fromFilePath(file.path);
    try {
      final chinese = await _chineseEngine.processImage(input);
      final text = chinese.text.trim();
      if (text.isNotEmpty) return text;
    } catch (_) {
      // Fall through to latin if chinese native lib missing / fails.
    }
    final latin = await _latinEngine.processImage(input);
    return latin.text.trim();
  }

  Future<void> dispose() async {
    await _chinese?.close();
    await _latin?.close();
    _chinese = null;
    _latin = null;
  }
}
