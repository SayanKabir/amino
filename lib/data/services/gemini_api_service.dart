import 'dart:convert';
import 'dart:typed_data';

import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:amino/core/constants/app_strings.dart';
import 'package:amino/domain/entities/nutritional_data.dart';

class GeminiApiService {
  static const String _apiKey = String.fromEnvironment(
    'GEMINI_API_KEY',
    defaultValue: '',
  );

  late final GenerativeModel _visionModel;
  late final GenerativeModel _textModel;

  static final GeminiApiService _instance = GeminiApiService._internal();
  factory GeminiApiService() => _instance;

  GeminiApiService._internal() {
    if (_apiKey.isEmpty) {
      return;
    }

    _visionModel = GenerativeModel(
      model: 'gemini-2.5-flash',
      apiKey: _apiKey,
      generationConfig: GenerationConfig(
        temperature: 0.1,
        maxOutputTokens: 1024,
        responseMimeType: 'application/json',
      ),
    );

    _textModel = GenerativeModel(
      model: 'gemini-2.5-flash',
      apiKey: _apiKey,
      generationConfig: GenerationConfig(
        temperature: 0.2,
        maxOutputTokens: 1024,
        responseMimeType: 'application/json',
      ),
    );
  }

  bool get isConfigured => _apiKey.isNotEmpty;

  Future<NutritionalData> analyzeImage(Uint8List imageBytes) async {
    if (!isConfigured) {
      return _mockImageAnalysis();
    }

    final prompt = TextPart(AppStrings.visionSystemPrompt);
    final imagePart = DataPart('image/jpeg', imageBytes);

    final response = await _visionModel.generateContent([
      Content.multi([prompt, imagePart]),
    ]);

    final text = response.text;
    if (text == null || text.isEmpty) {
      throw Exception('Empty response from Gemini Vision API');
    }

    final json = _parseJsonResponse(text);
    return NutritionalData.fromJson(json);
  }

  Future<NutritionalData> parseNaturalLanguage(String input) async {
    if (!isConfigured) {
      return _mockNlpParsing(input);
    }

    final prompt =
        '${AppStrings.nlpSystemPrompt}\n\nFood description: "$input"';

    final response = await _textModel.generateContent([
      Content.text(prompt),
    ]);

    final text = response.text;
    if (text == null || text.isEmpty) {
      throw Exception('Empty response from Gemini Text API');
    }

    final json = _parseJsonResponse(text);
    return NutritionalData.fromJson(json);
  }

  Map<String, dynamic> _parseJsonResponse(String text) {
    String cleaned = text.trim();

    if (cleaned.startsWith('```json')) {
      cleaned = cleaned.substring(7);
    } else if (cleaned.startsWith('```')) {
      cleaned = cleaned.substring(3);
    }
    if (cleaned.endsWith('```')) {
      cleaned = cleaned.substring(0, cleaned.length - 3);
    }
    cleaned = cleaned.trim();

    return json.decode(cleaned) as Map<String, dynamic>;
  }

  NutritionalData _mockImageAnalysis() {
    return const NutritionalData(
      calories: 450,
      protein: 25,
      carbs: 45,
      fiber: 6,
      foodItems: ['Grilled Chicken Breast', 'Brown Rice', 'Steamed Broccoli'],
    );
  }

  NutritionalData _mockNlpParsing(String input) {
    final lower = input.toLowerCase();

    if (lower.contains('egg')) {
      final count = RegExp(r'\d+').firstMatch(lower)?.group(0);
      final numEggs = int.tryParse(count ?? '1') ?? 1;
      return NutritionalData(
        calories: 78.0 * numEggs,
        protein: 6.3 * numEggs,
        carbs: 0.6 * numEggs,
        fiber: 0,
        foodItems: ['$numEggs Egg${numEggs > 1 ? 's' : ''}'],
      );
    }

    if (lower.contains('oat')) {
      return const NutritionalData(
        calories: 307,
        protein: 10.7,
        carbs: 54.8,
        fiber: 8.1,
        foodItems: ['Oatmeal (1 cup)'],
      );
    }

    return const NutritionalData(
      calories: 350,
      protein: 20,
      carbs: 40,
      fiber: 5,
      foodItems: ['Mixed Meal'],
    );
  }
}
