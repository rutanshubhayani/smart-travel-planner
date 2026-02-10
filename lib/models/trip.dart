import 'package:hive/hive.dart';
import 'place.dart';

part 'trip.g.dart';

@HiveType(typeId: 0)
class Trip extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String destination;

  @HiveField(2)
  DateTime startDate;

  @HiveField(3)
  DateTime endDate;

  @HiveField(4)
  List<String> placeIds;

  @HiveField(5)
  List<Map<String, dynamic>> placesData;

  @HiveField(6)
  DateTime createdAt;

  @HiveField(7)
  String? notes;

  Trip({
    required this.id,
    required this.destination,
    required this.startDate,
    required this.endDate,
    required this.placeIds,
    required this.placesData,
    required this.createdAt,
    this.notes,
  });

  List<Place> get places {
    return placesData.map((data) => Place.fromJson(data)).toList();
  }

  int get durationInDays {
    return endDate.difference(startDate).inDays + 1;
  }

  bool get isUpcoming {
    return startDate.isAfter(DateTime.now());
  }

  bool get isOngoing {
    final now = DateTime.now();
    return now.isAfter(startDate) && now.isBefore(endDate);
  }

  bool get isPast {
    return endDate.isBefore(DateTime.now());
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'destination': destination,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'placeIds': placeIds,
      'placesData': placesData,
      'createdAt': createdAt.toIso8601String(),
      'notes': notes,
    };
  }

  factory Trip.fromJson(Map<String, dynamic> json) {
    return Trip(
      id: json['id'],
      destination: json['destination'],
      startDate: DateTime.parse(json['startDate']),
      endDate: DateTime.parse(json['endDate']),
      placeIds: List<String>.from(json['placeIds']),
      placesData: List<Map<String, dynamic>>.from(json['placesData']),
      createdAt: DateTime.parse(json['createdAt']),
      notes: json['notes'],
    );
  }
}
