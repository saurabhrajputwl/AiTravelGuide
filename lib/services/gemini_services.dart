// import 'dart:convert';
// import 'package:ai_travelguide/models/trip_models.dart';
// import 'package:http/http.dart' as http;
// import '../core/constants/api_keys.dart';
//
// class GeminiService {
//   // static const String _baseUrl =
//   //     'https://generativelanguage.googleapis.com/v1beta/models/'
//   //     'gemini-1.5-flash-latest:generateContent';
//
//   static const String _baseUrl =
//       'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent';
//
//   Future<Map<String, dynamic>> generateItinerary(TripModel trip) async {
//     final prompt = '''
// You are an expert travel planner.
//
// Create a personalized travel itinerary.
//
// TRIP DETAILS:
// Destination: ${trip.destination}
// Duration: ${trip.days} days
// Dates: ${trip.startDate.toString().substring(0, 10)} to ${trip.endDate.toString().substring(0, 10)}
// Budget: Rs.${trip.budget.toStringAsFixed(0)}
// Interests: ${trip.interests.join(', ')}
// Travel Style: ${trip.travelStyle}
//
// Return ONLY valid JSON.
// Do not include markdown.
// Do not include explanations.
//
// {
//   "days": [
//     {
//       "day": 1,
//       "title": "Day Theme",
//       "activities": [
//         {
//           "time": "9:00 AM",
//           "activity": "Activity Name",
//           "description": "Short description",
//           "cost": 500
//         }
//       ]
//     }
//   ],
//   "estimatedCost": 15000,
//   "packingList": ["Sunglasses", "Power Bank"],
//   "safetyTips": ["Keep valuables secure"],
//   "budgetBreakdown": {
//     "transport": 3000,
//     "accommodation": 6000,
//     "food": 4000,
//     "activities": 2000
//   }
// }
// ''';
//
//     final response = await http.post(
//       Uri.parse('$_baseUrl?key=${ApiKeys.gemini}'),
//       headers: {
//         'Content-Type': 'application/json',
//       },
//       body: jsonEncode({
//         'contents': [
//           {
//             'parts': [
//               {'text': prompt}
//             ]
//           }
//         ],
//         'generationConfig': {
//           'temperature': 0.7,
//           'maxOutputTokens': 2048,
//           'responseMimeType': 'application/json',
//         }
//       }),
//     );
//
//     print('Status Code: ${response.statusCode}');
//     print('Response Body: ${response.body}');
//
//     if (response.statusCode != 200) {
//       throw Exception(
//         'Gemini error ${response.statusCode}: ${response.body}',
//       );
//     }
//
//     final data = jsonDecode(response.body);
//
//     if (data['candidates'] == null ||
//         data['candidates'].isEmpty ||
//         data['candidates'][0]['content'] == null) {
//       throw Exception('Invalid Gemini response');
//     }
//
//     final text =
//     data['candidates'][0]['content']['parts'][0]['text'] as String;
//
//     final clean = text
//         .replaceAll('```json', '')
//         .replaceAll('```', '')
//         .trim();
//
//     print('Clean JSON: $clean');
//
//     return jsonDecode(clean) as Map<String, dynamic>;
//   }
//
//   Future<String> chat(String message, String context) async {
//     final response = await http.post(
//       Uri.parse('$_baseUrl?key=${ApiKeys.gemini}'),
//       headers: {
//         'Content-Type': 'application/json',
//       },
//       body: jsonEncode({
//         'contents': [
//           {
//             'parts': [
//               {
//                 'text': '''
// You are TravelMate AI.
//
// Trip Context:
// $context
//
// User Question:
// $message
//
// Reply helpfully and concisely in 2-4 sentences.
// '''
//               }
//             ]
//           }
//         ]
//       }),
//     );
//
//     if (response.statusCode != 200) {
//       return 'Sorry, something went wrong.';
//     }
//
//     final data = jsonDecode(response.body);
//     return data['candidates'][0]['content']['parts'][0]['text'];
//   }
// }

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/constants/api_keys.dart';
import '../models/trip_models.dart';

class GeminiService {
  static const String _baseUrl =
      'https://openrouter.ai/api/v1/chat/completions';

  // static const String _model =
  //     'meta-llama/llama-3.1-8b-instruct:free';

  static const String _model = 'openai/gpt-4o-mini';

  // static const String _model =
  //     'deepseek/deepseek-chat-v3-0324:free';

  Future<Map<String, dynamic>> generateItinerary(TripModel trip) async {
    final prompt = '''
You are an expert travel planner.

Create a personalized travel itinerary.

TRIP DETAILS:
Destination: ${trip.destination}
Duration: ${trip.days} days
Dates: ${trip.startDate.toString().substring(0, 10)} to ${trip.endDate.toString().substring(0, 10)}
Budget: Rs.${trip.budget.toStringAsFixed(0)}
Interests: ${trip.interests.join(', ')}
Travel Style: ${trip.travelStyle}

Return ONLY valid JSON.

{
  "days": [
    {
      "day": 1,
      "title": "Day Theme",
      "activities": [
        {
          "time": "9:00 AM",
          "activity": "Activity Name",
          "description": "Short description",
          "cost": 500
        }
      ]
    }
  ],
  "estimatedCost": 15000,
  "packingList": ["Sunglasses", "Power Bank"],
  "safetyTips": ["Keep valuables secure"],
  "budgetBreakdown": {
    "transport": 3000,
    "accommodation": 6000,
    "food": 4000,
    "activities": 2000
  }
}
''';

    final response = await http.post(
      Uri.parse(_baseUrl),
      headers: {
        'Authorization': 'Bearer ${ApiKeys.openRouter}',
        'Content-Type': 'application/json',
        'HTTP-Referer': 'https://travelmate-ai.app',
        'X-Title': 'TravelMate AI',
      },
      body: jsonEncode({
        'model': _model,
        'messages': [
          {
            'role': 'user',
            'content': prompt,
          }
        ],
        'temperature': 0.7,
      }),
    );

    print('Status Code: ${response.statusCode}');
    print('Response Body: ${response.body}');

    if (response.statusCode != 200) {
      throw Exception(
        'OpenRouter error ${response.statusCode}: ${response.body}',
      );
    }

    final data = jsonDecode(response.body);
    final text = data['choices'][0]['message']['content'] as String;

    final clean = text
        .replaceAll('```json', '')
        .replaceAll('```', '')
        .trim();

    return jsonDecode(clean) as Map<String, dynamic>;
  }

  Future<String> chat(String message, String context) async {
    final response = await http.post(
      Uri.parse(_baseUrl),
      headers: {
        'Authorization': 'Bearer ${ApiKeys.openRouter}',
        'Content-Type': 'application/json',
        'HTTP-Referer': 'https://travelmate-ai.app',
        'X-Title': 'TravelMate AI',
      },
      body: jsonEncode({
        'model': _model,
        'messages': [
          {
            'role': 'system',
            'content': 'You are TravelMate AI.',
          },
          {
            'role': 'user',
            'content': '''
Trip Context:
$context

User Question:
$message
''',
          }
        ],
      }),
    );

    if (response.statusCode != 200) {
      return 'Sorry, something went wrong.';
    }

    final data = jsonDecode(response.body);
    return data['choices'][0]['message']['content'];
  }
}