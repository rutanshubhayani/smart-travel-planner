class Place {
  final String id;
  final String name;
  final String description;
  final double latitude;
  final double longitude;
  final String? imageUrl;
  final double? rating;
  final String? category;
  final String? address;

  Place({
    required this.id,
    required this.name,
    required this.description,
    required this.latitude,
    required this.longitude,
    this.imageUrl,
    this.rating,
    this.category,
    this.address,
  });

  factory Place.fromJson(Map<String, dynamic> json) {
    return Place(
      id: json['xid'] ?? json['id'] ?? '',
      name: json['name'] ?? 'Unknown Place',
      description: json['info']?['descr'] ?? json['description'] ?? '',
      latitude: (json['point']?['lat'] ?? json['lat'] ?? 0.0).toDouble(),
      longitude: (json['point']?['lon'] ?? json['lon'] ?? 0.0).toDouble(),
      imageUrl: json['preview']?['source'] ?? json['image'],
      rating: json['rate']?.toDouble(),
      category: json['kinds']?.split(',').first ?? json['category'],
      address: json['address']?['road'] ?? json['address'],
    );
  }

  factory Place.fromGoogleJson(Map<String, dynamic> json, String apiKey) {
    String? photoUrl;
    if (json['photos'] != null && (json['photos'] as List).isNotEmpty) {
      final photoReference = json['photos'][0]['photo_reference'];
      photoUrl =
          'https://maps.googleapis.com/maps/api/place/photo?maxwidth=400&photo_reference=$photoReference&key=$apiKey';
    }

    String category = 'Place';
    if (json['types'] != null && (json['types'] as List).isNotEmpty) {
      String type = json['types'][0].toString();
      category = type.replaceAll('_', ' ').capitalize();
    }

    return Place(
      id: json['place_id'] ?? '',
      name: json['name'] ?? 'Unknown Place',
      description: json['vicinity'] ?? json['formatted_address'] ?? '',
      latitude: (json['geometry']?['location']?['lat'] ?? 0.0).toDouble(),
      longitude: (json['geometry']?['location']?['lng'] ?? 0.0).toDouble(),
      imageUrl: photoUrl,
      rating: json['rating']?.toDouble(),
      category: category,
      address: json['formatted_address'] ?? json['vicinity'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'lat': latitude,
      'lon': longitude,
      'image': imageUrl,
      'rating': rating,
      'category': category,
      'address': address,
    };
  }

  Place copyWith({
    String? id,
    String? name,
    String? description,
    double? latitude,
    double? longitude,
    String? imageUrl,
    double? rating,
    String? category,
    String? address,
  }) {
    return Place(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      imageUrl: imageUrl ?? this.imageUrl,
      rating: rating ?? this.rating,
      category: category ?? this.category,
      address: address ?? this.address,
    );
  }
}

extension StringExtension on String {
  String capitalize() {
    if (isEmpty) return this;
    return "${this[0].toUpperCase()}${substring(1)}";
  }
}
