import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../models/meal_analysis_model.dart';

class MealAnalysisException implements Exception {
  final String message;

  const MealAnalysisException(this.message);

  @override
  String toString() => message;
}

class MealAnalysisService {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://capitol-vitamins-routing.ngrok-free.dev',
  );

  Future<MealAnalysisModel> analyzeMeal(
    String mealDescription, {
    Uint8List? imageBytes,
  }) async {
    final description = mealDescription.trim();

    final hasImage = imageBytes != null && imageBytes.isNotEmpty;

    if (description.isEmpty && !hasImage) {
      throw const MealAnalysisException(
        'Please select a photo or describe your meal.',
      );
    }

    final client = http.Client();

    try {
      final uri = Uri.parse('$baseUrl/api/analyze-meal');

      final request = http.MultipartRequest('POST', uri);
      request.headers['ngrok-skip-browser-warning'] = '1';

      if (description.isNotEmpty) {
        request.fields['description'] = description;
      }

      if (hasImage) {
        request.files.add(
          http.MultipartFile.fromBytes(
            'image',
            imageBytes,
            filename: 'meal_image',
          ),
        );
      }

      final response = await client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(const Duration(seconds: 90));

      final decoded =
          jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;

      if (response.statusCode != 200 || decoded['success'] != true) {
        throw MealAnalysisException(
          decoded['error']?.toString() ?? 'Meal analysis failed.',
        );
      }

      return MealAnalysisModel.fromJson(
        Map<String, dynamic>.from(decoded['data'] as Map),
        description: description,
      );
    } on TimeoutException {
      throw const MealAnalysisException(
        'Analysis took too long. Please try again.',
      );
    } on http.ClientException {
      throw const MealAnalysisException('Cannot connect to the AI backend.');
    } on FormatException {
      throw const MealAnalysisException('Invalid response from the server.');
    } finally {
      client.close();
    }
  }
}
