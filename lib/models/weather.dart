class Weather {
  final double temperature;
  final String condition;
  final String description;
  final double humidity;
  final double windSpeed;
  final String icon;
  final double? feelsLike;
  final int? pressure;

  Weather({
    required this.temperature,
    required this.condition,
    required this.description,
    required this.humidity,
    required this.windSpeed,
    required this.icon,
    this.feelsLike,
    this.pressure,
  });

  factory Weather.fromJson(Map<String, dynamic> json) {
    final main = json['main'] ?? {};
    final weather = (json['weather'] as List?)?.first ?? {};
    final wind = json['wind'] ?? {};

    return Weather(
      temperature: (main['temp'] ?? 0.0).toDouble(),
      condition: weather['main'] ?? 'Unknown',
      description: weather['description'] ?? '',
      humidity: (main['humidity'] ?? 0.0).toDouble(),
      windSpeed: (wind['speed'] ?? 0.0).toDouble(),
      icon: weather['icon'] ?? '01d',
      feelsLike: main['feels_like']?.toDouble(),
      pressure: main['pressure']?.toInt(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'temperature': temperature,
      'condition': condition,
      'description': description,
      'humidity': humidity,
      'windSpeed': windSpeed,
      'icon': icon,
      'feelsLike': feelsLike,
      'pressure': pressure,
    };
  }

  String get iconUrl => 'https://openweathermap.org/img/wn/$icon@2x.png';

  String get temperatureCelsius => '${temperature.toStringAsFixed(1)}°C';

  String get humidityPercent => '${humidity.toStringAsFixed(0)}%';

  String get windSpeedKmh => '${(windSpeed * 3.6).toStringAsFixed(1)} km/h';
}
