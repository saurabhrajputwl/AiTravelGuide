
class TripModel {
  final String? id;
  final String userId;
  final String destination;
  final DateTime startDate;
  final DateTime endDate;
  final double budget;
  final List<String> interests;
  final String travelStyle;
  final String? itinerary;
  final String? packingList;
  final String? safetyTips;
  final double? estimatedCost;
  final DateTime createdAt;

  TripModel({
    this.id,
    required this.userId,
    required this.destination,
    required this.startDate,
    required this.endDate,
    required this.budget,
    required this.interests,
    required this.travelStyle,
    this.itinerary,
    this.packingList,
    this.safetyTips,
    this.estimatedCost,
    required this.createdAt,
  });

  int get days => endDate.difference(startDate).inDays + 1;

  Map<String, dynamic> toMap() => {
    'userId': userId,
    'destination': destination,
    'startDate': startDate.toIso8601String(),
    'endDate': endDate.toIso8601String(),
    'budget': budget,
    'interests': interests,
    'travelStyle': travelStyle,
    'itinerary': itinerary,
    'packingList': packingList,
    'safetyTips': safetyTips,
    'estimatedCost': estimatedCost,
    'createdAt': createdAt.toIso8601String(),
  };

  factory TripModel.fromMap(Map<String, dynamic> map, String docId) {
    return TripModel(
      id: docId,
      userId: map['userId'] ?? '',
      destination: map['destination'] ?? '',
      startDate: DateTime.parse(map['startDate']),
      endDate: DateTime.parse(map['endDate']),
      budget: (map['budget'] ?? 0).toDouble(),
      interests: List<String>.from(map['interests'] ?? []),
      travelStyle: map['travelStyle'] ?? 'Budget',
      itinerary: map['itinerary'],
      packingList: map['packingList'],
      safetyTips: map['safetyTips'],
      estimatedCost: map['estimatedCost']?.toDouble(),
      createdAt: DateTime.parse(map['createdAt']),
    );
  }
}
