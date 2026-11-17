import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../models/trip_plan.dart';

class AiService {
  GenerativeModel? _model;
  bool _isAiAvailable = false;

  AiService({String? apiKey}) {
    if (apiKey != null && apiKey.isNotEmpty) {
      try {
        _model = GenerativeModel(
          model: 'gemini-1.5-flash',
          apiKey: apiKey,
          generationConfig: GenerationConfig(
            responseMimeType: 'application/json',
            temperature: 0.7,
          ),
        );
        _isAiAvailable = true;
      } catch (_) {
        _isAiAvailable = false;
      }
    }
  }

  Future<TripPlan> generateTravelPlan({
    required String userId,
    required String destination,
    required int durationDays,
    required String budgetCategory,
    required String travelStyle,
    List<String> interests = const [],
  }) async {
    final prompt = '''
You are an expert travel consultant. Generate a structured JSON travel itinerary for a trip.

Destination: $destination
Duration: $durationDays days
Budget: $budgetCategory
Travel Style: $travelStyle
Interests: ${interests.isEmpty ? "Sightseeing, Local Cuisine, Culture" : interests.join(", ")}

Respond ONLY with valid JSON using the exact schema below, without markdown backticks or formatting:

{
  "overview": "Detailed overview of the trip experience",
  "totalEstimatedCost": "Estimated total cost range e.g. \$800 - \$1200",
  "dailyItineraries": [
    {
      "dayNumber": 1,
      "title": "Day Title, e.g. Arrival & Historical Walk",
      "activities": [
        {
          "time": "09:00 AM",
          "title": "Activity Title",
          "description": "Detailed description of activity",
          "location": "Specific landmark/location name",
          "estimatedCost": "\$20",
          "category": "Sightseeing / Food / Relaxation / Adventure / Culture"
        }
      ]
    }
  ]
}
''';

    if (_isAiAvailable && _model != null) {
      try {
        final content = [Content.text(prompt)];
        final response = await _model!.generateContent(content);
        final responseText = response.text;

        if (responseText != null && responseText.isNotEmpty) {
          final cleanedJson = _cleanJsonString(responseText);
          final decoded = jsonDecode(cleanedJson);

          final dailyItineraries = (decoded['dailyItineraries'] as List<dynamic>?)
                  ?.map((d) => DailyItinerary.fromMap(Map<String, dynamic>.from(d)))
                  .toList() ??
              [];

          return TripPlan(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            userId: userId,
            destination: destination,
            durationDays: durationDays,
            budgetCategory: budgetCategory,
            travelStyle: travelStyle,
            overview: decoded['overview']?.toString() ?? 'A tailored trip to $destination.',
            dailyItineraries: dailyItineraries,
            totalEstimatedCost: decoded['totalEstimatedCost']?.toString() ?? '\$500',
            createdAt: DateTime.now(),
          );
        }
      } catch (_) {
        // Fallback to local intelligent travel planner template
      }
    }

    return _generateFallbackTripPlan(
      userId: userId,
      destination: destination,
      durationDays: durationDays,
      budgetCategory: budgetCategory,
      travelStyle: travelStyle,
      interests: interests,
    );
  }

  String _cleanJsonString(String raw) {
    String str = raw.trim();
    if (str.startsWith('```json')) {
      str = str.substring(7);
    } else if (str.startsWith('```')) {
      str = str.substring(3);
    }
    if (str.endsWith('```')) {
      str = str.substring(0, str.length - 3);
    }
    return str.trim();
  }

  TripPlan _generateFallbackTripPlan({
    required String userId,
    required String destination,
    required int durationDays,
    required String budgetCategory,
    required String travelStyle,
    required List<String> interests,
  }) {
    final List<DailyItinerary> days = [];

    for (int day = 1; day <= durationDays; day++) {
      List<ItineraryActivity> activities = [];

      if (day == 1) {
        activities = [
          ItineraryActivity(
            time: '09:00 AM',
            title: 'Arrival & Check-in',
            description: 'Arrive at $destination, check into accommodations, and unpack.',
            location: 'Central $destination',
            estimatedCost: '\$50',
            category: 'Transport',
          ),
          ItineraryActivity(
            time: '01:00 PM',
            title: 'Welcome Local Lunch',
            description: 'Enjoy regional authentic cuisine at a top-rated local dining spot.',
            location: 'Old Town Market',
            estimatedCost: '\$25',
            category: 'Food',
          ),
          ItineraryActivity(
            time: '04:00 PM',
            title: '$travelStyle Orientation Walk',
            description: 'Explore key landmarks and immerse in local culture around central streets.',
            location: 'City Square',
            estimatedCost: 'Free',
            category: 'Sightseeing',
          ),
        ];
      } else if (day == durationDays) {
        activities = [
          ItineraryActivity(
            time: '09:30 AM',
            title: 'Souvenir Shopping & Café Morning',
            description: 'Pick up local crafts, artisan goods, and enjoy coffee.',
            location: 'Artisan Quarter',
            estimatedCost: '\$35',
            category: 'Culture',
          ),
          ItineraryActivity(
            time: '02:00 PM',
            title: 'Farewell Scenic Viewpoint',
            description: 'Capture final photos from panoramic vista point.',
            location: 'Skyline Overlook',
            estimatedCost: '\$15',
            category: 'Relaxation',
          ),
          ItineraryActivity(
            time: '06:00 PM',
            title: 'Departure Preparation',
            description: 'Head to airport or station for departure.',
            location: 'Transit Hub',
            estimatedCost: '\$40',
            category: 'Transport',
          ),
        ];
      } else {
        activities = [
          ItineraryActivity(
            time: '09:00 AM',
            title: 'Highlights of $destination Tour',
            description: 'Discover famous historical sites and architectural marvels.',
            location: 'Cultural Heritage Zone',
            estimatedCost: '\$30',
            category: 'Culture',
          ),
          ItineraryActivity(
            time: '01:30 PM',
            title: 'Gourmet Food Tasting',
            description: 'Sample street food delicacies and signature dishes.',
            location: 'Gourmet Lane',
            estimatedCost: '\$20',
            category: 'Food',
          ),
          ItineraryActivity(
            time: '05:00 PM',
            title: '$travelStyle Adventure & Leisure',
            description: 'Engage in scenic parks, museum tours, or curated activities.',
            location: 'Botanical Gardens',
            estimatedCost: '\$15',
            category: 'Adventure',
          ),
        ];
      }

      days.add(DailyItinerary(
        dayNumber: day,
        title: 'Day $day: Explore & Experience $destination',
        activities: activities,
      ));
    }

    final estimatedBudget = budgetCategory == 'Budget'
        ? '\$${durationDays * 80}'
        : budgetCategory == 'Luxury'
            ? '\$${durationDays * 350}'
            : '\$${durationDays * 180}';

    return TripPlan(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: userId,
      destination: destination,
      durationDays: durationDays,
      budgetCategory: budgetCategory,
      travelStyle: travelStyle,
      overview:
          'Experience a $durationDays-day $travelStyle getaway in $destination tailored for a $budgetCategory budget, covering top highlights and local favorites.',
      dailyItineraries: days,
      totalEstimatedCost: estimatedBudget,
      createdAt: DateTime.now(),
    );
  }
}
