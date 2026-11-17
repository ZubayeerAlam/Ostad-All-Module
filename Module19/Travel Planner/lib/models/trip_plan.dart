class ItineraryActivity {
  final String time;
  final String title;
  final String description;
  final String location;
  final String estimatedCost;
  final String category;

  const ItineraryActivity({
    required this.time,
    required this.title,
    required this.description,
    required this.location,
    required this.estimatedCost,
    required this.category,
  });

  factory ItineraryActivity.fromMap(Map<String, dynamic> map) {
    return ItineraryActivity(
      time: map['time']?.toString() ?? '',
      title: map['title']?.toString() ?? '',
      description: map['description']?.toString() ?? '',
      location: map['location']?.toString() ?? '',
      estimatedCost: map['estimatedCost']?.toString() ?? '',
      category: map['category']?.toString() ?? 'Activity',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'time': time,
      'title': title,
      'description': description,
      'location': location,
      'estimatedCost': estimatedCost,
      'category': category,
    };
  }
}

class DailyItinerary {
  final int dayNumber;
  final String title;
  final List<ItineraryActivity> activities;

  const DailyItinerary({
    required this.dayNumber,
    required this.title,
    required this.activities,
  });

  factory DailyItinerary.fromMap(Map<String, dynamic> map) {
    return DailyItinerary(
      dayNumber: (map['dayNumber'] as num?)?.toInt() ?? 1,
      title: map['title']?.toString() ?? 'Day Itinerary',
      activities: (map['activities'] as List<dynamic>?)
              ?.map((item) => ItineraryActivity.fromMap(Map<String, dynamic>.from(item)))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'dayNumber': dayNumber,
      'title': title,
      'activities': activities.map((a) => a.toMap()).toList(),
    };
  }
}

class TripPlan {
  final String id;
  final String userId;
  final String destination;
  final int durationDays;
  final String budgetCategory;
  final String travelStyle;
  final String overview;
  final List<DailyItinerary> dailyItineraries;
  final String totalEstimatedCost;
  final DateTime createdAt;

  const TripPlan({
    required this.id,
    required this.userId,
    required this.destination,
    required this.durationDays,
    required this.budgetCategory,
    required this.travelStyle,
    required this.overview,
    required this.dailyItineraries,
    required this.totalEstimatedCost,
    required this.createdAt,
  });

  factory TripPlan.fromMap(Map<String, dynamic> map, String id) {
    return TripPlan(
      id: id,
      userId: map['userId']?.toString() ?? '',
      destination: map['destination']?.toString() ?? '',
      durationDays: (map['durationDays'] as num?)?.toInt() ?? 1,
      budgetCategory: map['budgetCategory']?.toString() ?? 'Moderate',
      travelStyle: map['travelStyle']?.toString() ?? 'General',
      overview: map['overview']?.toString() ?? '',
      dailyItineraries: (map['dailyItineraries'] as List<dynamic>?)
              ?.map((item) => DailyItinerary.fromMap(Map<String, dynamic>.from(item)))
              .toList() ??
          [],
      totalEstimatedCost: map['totalEstimatedCost']?.toString() ?? '\$0',
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'destination': destination,
      'durationDays': durationDays,
      'budgetCategory': budgetCategory,
      'travelStyle': travelStyle,
      'overview': overview,
      'dailyItineraries': dailyItineraries.map((d) => d.toMap()).toList(),
      'totalEstimatedCost': totalEstimatedCost,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
