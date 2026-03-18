import 'dart:convert';
import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter/foundation.dart';

class AIService {
  static Future<Map<String, dynamic>> generateRecommendation({
    required String destination,
    required int days,
    required double budget,
    required int participants,
    required String travelType,
  }) async {
    try {
      // Correct initialization pattern (same as your BMI reference code)
      final model = FirebaseAI.googleAI().generativeModel(
        model: 'gemini-2.5-flash', // or 'gemini-2.5-flash-lite' / 'gemini-3.1-flash' if needed
        generationConfig: GenerationConfig(
          temperature: 0.7,
          topP: 0.95,
          maxOutputTokens: 2048,
          responseMimeType: 'application/json',
        ),
        systemInstruction: Content.system('''
You are a professional travel planner. Respond with valid JSON only. 
No extra text, no markdown, no explanations.

Use exactly this structure:

{
  "destination": "string",
  "durationDays": number,
  "budgetRM": number,
  "participants": number,
  "travelType": "string",
  "topActivities": array of strings (5-8 realistic activities),
  "quickTips": "string (2-4 short practical tips)",
  "estimatedCost": number (must be <= budgetRM),
  "itinerarySummary": "string (3-5 sentence overview)",
  "bestTimeToVisit": "string (best months or season)"
}

Make the plan realistic, attractive, and suitable for the budget, duration, and number of people.
        '''),
      );

      final prompt = '''
Create a personalized travel recommendation for:

- Destination: $destination
- Duration: $days days
- Budget: RM ${budget.toInt()}
- Participants: $participants people
- Travel style: $travelType

Return ONLY the JSON object.
''';

      final response = await model.generateContent([Content.text(prompt)]);

      String text = response.text?.trim() ?? '';
      if (text.isEmpty) {
        throw Exception('No response from AI model');
      }

      // Handle if Gemini sometimes wraps output in markdown
      if (text.startsWith('```json')) {
        text = text.substring(7, text.length - 3).trim();
      } else if (text.startsWith('```')) {
        text = text.substring(3, text.length - 3).trim();
      }

      final Map<String, dynamic> data = jsonDecode(text);

      // Simple validation to ensure structure is usable
      if (!data.containsKey('topActivities') || data['topActivities'] is! List) {
        throw Exception('AI response has invalid format');
      }

      return data;
    } catch (e, stackTrace) {
      debugPrint('AI Recommendation failed: $e\n$stackTrace');
      rethrow;
    }
  }
}