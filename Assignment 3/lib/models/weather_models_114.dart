class WeatherException114 implements Exception {
  final String message;
  final int code;

  const WeatherException114(this.message, {this.code = 500});

  @override
  String toString() => message;
}

class HourlyPoint114 {
  final String timeLabel;
  final double tempCelsius;
  final String condition;
  final int popPercent;

  const HourlyPoint114({
    required this.timeLabel,
    required this.tempCelsius,
    required this.condition,
    required this.popPercent,
  });
}

class DailyForecast114 {
  final String dayName;
  final String dateLabel;
  final double highCelsius;
  final double lowCelsius;
  final String condition;
  final String description;
  final int humidity;
  final double windSpeed;

  const DailyForecast114({
    required this.dayName,
    required this.dateLabel,
    required this.highCelsius,
    required this.lowCelsius,
    required this.condition,
    required this.description,
    required this.humidity,
    required this.windSpeed,
  });
}

class TelemetryWeather114 {
  final String city;
  final String country;
  final double latitude;
  final double longitude;
  final double tempCelsius;
  final double feelsLikeCelsius;
  final double tempMinCelsius;
  final double tempMaxCelsius;
  final String condition;
  final String description;
  final String iconCode;
  final int humidity;
  final double windSpeed;
  final int windDegree;
  final int pressureHpa;
  final int visibilityMeters;
  final int cloudinessPercent;
  final int sunriseUnix;
  final int sunsetUnix;
  final int timezoneOffsetSeconds;
  final DateTime fetchedAt;
  final bool isLiveOpenWeather;
  final List<HourlyPoint114> hourly;
  final List<DailyForecast114> daily;

  const TelemetryWeather114({
    required this.city,
    required this.country,
    required this.latitude,
    required this.longitude,
    required this.tempCelsius,
    required this.feelsLikeCelsius,
    required this.tempMinCelsius,
    required this.tempMaxCelsius,
    required this.condition,
    required this.description,
    required this.iconCode,
    required this.humidity,
    required this.windSpeed,
    required this.windDegree,
    required this.pressureHpa,
    required this.visibilityMeters,
    required this.cloudinessPercent,
    required this.sunriseUnix,
    required this.sunsetUnix,
    required this.timezoneOffsetSeconds,
    required this.fetchedAt,
    required this.isLiveOpenWeather,
    required this.hourly,
    required this.daily,
  });

  double displayTemp(bool useFahrenheit) =>
      useFahrenheit ? (tempCelsius * 9 / 5) + 32 : tempCelsius;

  double displayFeelsLike(bool useFahrenheit) =>
      useFahrenheit ? (feelsLikeCelsius * 9 / 5) + 32 : feelsLikeCelsius;

  double displayMin(bool useFahrenheit) =>
      useFahrenheit ? (tempMinCelsius * 9 / 5) + 32 : tempMinCelsius;

  double displayMax(bool useFahrenheit) =>
      useFahrenheit ? (tempMaxCelsius * 9 / 5) + 32 : tempMaxCelsius;

  String get windDirectionCardinal {
    const dirs = ['N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW'];
    final idx = ((windDegree + 22.5) ~/ 45) % 8;
    return dirs[idx];
  }

  String get visibilityKm => (visibilityMeters / 1000.0).toStringAsFixed(1);

  String formatClock(int unixSeconds) {
    final dt = DateTime.fromMillisecondsSinceEpoch(
      (unixSeconds + timezoneOffsetSeconds) * 1000,
      isUtc: true,
    );
    final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final amPm = dt.hour >= 12 ? 'PM' : 'AM';
    final minStr = dt.minute.toString().padLeft(2, '0');
    return '$hour12:$minStr $amPm';
  }
}
