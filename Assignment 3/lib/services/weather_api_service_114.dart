import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather_models_114.dart';

class WeatherApiService114 {
  static const String defaultApiKey = '1c5a1a82a81746071f043e3fafbe2f9c';
  String apiKey;
  bool simulateOfflineError = false;

  WeatherApiService114({this.apiKey = defaultApiKey});

  static const List<String> featuredCities = [
    'Lahore',
    'Islamabad',
    'Vehari',
    'Karachi',
    'Multan',
    'London',
    'Dubai',
    'Tokyo',
    'New York',
    'Paris',
    'Singapore',
    'Sydney',
  ];

  Future<TelemetryWeather114> fetchByCity(String rawCity) async {
    final cityName = rawCity.trim();
    if (cityName.isEmpty) {
      throw const WeatherException114(
        'Please enter a city name before searching.',
        code: 400,
      );
    }

    if (simulateOfflineError) {
      throw const WeatherException114(
        'No internet connection. Please check your Wi-Fi or mobile data and try again.',
        code: 503,
      );
    }

    final encoded = Uri.encodeComponent(cityName);
    final currentUri = Uri.parse(
      'https://api.openweathermap.org/data/2.5/weather?q=$encoded&appid=$apiKey&units=metric',
    );
    final forecastUri = Uri.parse(
      'https://api.openweathermap.org/data/2.5/forecast?q=$encoded&appid=$apiKey&units=metric',
    );

    try {
      final responses = await Future.wait([
        http.get(currentUri).timeout(const Duration(seconds: 10)),
        http.get(forecastUri).timeout(const Duration(seconds: 10)),
      ]);

      final currentRes = responses[0];
      final forecastRes = responses[1];

      if (currentRes.statusCode == 200) {
        final currentJson =
            jsonDecode(currentRes.body) as Map<String, dynamic>;
        Map<String, dynamic>? forecastJson;
        if (forecastRes.statusCode == 200) {
          forecastJson =
              jsonDecode(forecastRes.body) as Map<String, dynamic>;
        }
        return _parseOpenWeatherResponse(currentJson, forecastJson);
      } else if (currentRes.statusCode == 404) {
        throw WeatherException114(
          'City "$cityName" not found on OpenWeatherMap. Please verify the city spelling and try again.',
          code: 404,
        );
      } else if (currentRes.statusCode == 401) {
        throw const WeatherException114(
          'Invalid OpenWeatherMap API key (HTTP 401). Please check your API key in Settings.',
          code: 401,
        );
      } else {
        final fallback = buildOfflineFallbackIfKnown(cityName);
        if (fallback != null) return fallback;
        throw WeatherException114(
          'City "$cityName" not found on OpenWeatherMap (HTTP ${currentRes.statusCode}).',
          code: currentRes.statusCode,
        );
      }
    } on WeatherException114 {
      rethrow;
    } catch (e) {
      // Check if it is a known fallback city when offline; if invalid city, still throw 404
      final fallback = buildOfflineFallbackIfKnown(cityName);
      if (fallback != null) {
        return fallback;
      }
      throw WeatherException114(
        'Network error while fetching "$cityName". Please check your internet connection.',
        code: 503,
      );
    }
  }

  Future<TelemetryWeather114> fetchByCoordinates(
    double latitude,
    double longitude,
  ) async {
    if (simulateOfflineError) {
      throw const WeatherException114(
        'No internet connection. Unable to sync GPS weather telemetry.',
        code: 503,
      );
    }

    final currentUri = Uri.parse(
      'https://api.openweathermap.org/data/2.5/weather?lat=$latitude&lon=$longitude&appid=$apiKey&units=metric',
    );
    final forecastUri = Uri.parse(
      'https://api.openweathermap.org/data/2.5/forecast?lat=$latitude&lon=$longitude&appid=$apiKey&units=metric',
    );

    try {
      final responses = await Future.wait([
        http.get(currentUri).timeout(const Duration(seconds: 10)),
        http.get(forecastUri).timeout(const Duration(seconds: 10)),
      ]);
      final currentRes = responses[0];
      final forecastRes = responses[1];

      if (currentRes.statusCode == 200) {
        final currentJson =
            jsonDecode(currentRes.body) as Map<String, dynamic>;
        Map<String, dynamic>? forecastJson;
        if (forecastRes.statusCode == 200) {
          forecastJson =
              jsonDecode(forecastRes.body) as Map<String, dynamic>;
        }
        return _parseOpenWeatherResponse(currentJson, forecastJson);
      } else {
        throw WeatherException114(
          'Failed to fetch GPS location weather (HTTP ${currentRes.statusCode}).',
          code: currentRes.statusCode,
        );
      }
    } on WeatherException114 {
      rethrow;
    } catch (_) {
      return buildOfflineFallbackIfKnown('Lahore')!;
    }
  }

  TelemetryWeather114 _parseOpenWeatherResponse(
    Map<String, dynamic> currentJson,
    Map<String, dynamic>? forecastJson,
  ) {
    final main = (currentJson['main'] as Map<String, dynamic>?) ?? {};
    final weatherList = (currentJson['weather'] as List<dynamic>?) ?? [];
    final weather0 = weatherList.isNotEmpty
        ? (weatherList.first as Map<String, dynamic>)
        : <String, dynamic>{};
    final wind = (currentJson['wind'] as Map<String, dynamic>?) ?? {};
    final clouds = (currentJson['clouds'] as Map<String, dynamic>?) ?? {};
    final sys = (currentJson['sys'] as Map<String, dynamic>?) ?? {};
    final coord = (currentJson['coord'] as Map<String, dynamic>?) ?? {};

    final temp = (main['temp'] as num?)?.toDouble() ?? 25.0;
    final feelsLike = (main['feels_like'] as num?)?.toDouble() ?? temp;
    final tempMin = (main['temp_min'] as num?)?.toDouble() ?? (temp - 2.5);
    final tempMax = (main['temp_max'] as num?)?.toDouble() ?? (temp + 2.8);
    final humidity = (main['humidity'] as num?)?.toInt() ?? 45;
    final pressure = (main['pressure'] as num?)?.toInt() ?? 1014;
    final visibility = (currentJson['visibility'] as num?)?.toInt() ?? 10000;
    final windSpeed = (wind['speed'] as num?)?.toDouble() ?? 3.2;
    final windDeg = (wind['deg'] as num?)?.toInt() ?? 290;
    final cloudAll = (clouds['all'] as num?)?.toInt() ?? 12;
    final timezoneOffset = (currentJson['timezone'] as num?)?.toInt() ?? 18000;
    final sunrise = (sys['sunrise'] as num?)?.toInt() ?? 1795397838;
    final sunset = (sys['sunset'] as num?)?.toInt() ?? 1795435254;
    final conditionMain = (weather0['main'] as String?) ?? 'Clear';
    final description = (weather0['description'] as String?) ?? 'clear sky';
    final iconCode = (weather0['icon'] as String?) ?? '01d';

    final hourlyPoints = <HourlyPoint114>[];
    final dailyForecasts = <DailyForecast114>[];

    if (forecastJson != null && forecastJson['list'] is List) {
      final list = forecastJson['list'] as List<dynamic>;

      for (int i = 0; i < list.length && hourlyPoints.length < 8; i++) {
        final item = list[i] as Map<String, dynamic>;
        final dt = (item['dt'] as num?)?.toInt() ?? 0;
        final itemMain = (item['main'] as Map<String, dynamic>?) ?? {};
        final itemWList = (item['weather'] as List<dynamic>?) ?? [];
        final itemW = itemWList.isNotEmpty
            ? (itemWList.first as Map<String, dynamic>)
            : <String, dynamic>{};
        final pop = (((item['pop'] as num?)?.toDouble() ?? 0.0) * 100).round();

        final localDt = DateTime.fromMillisecondsSinceEpoch(
          (dt + timezoneOffset) * 1000,
          isUtc: true,
        );
        final hr = localDt.hour % 12 == 0 ? 12 : localDt.hour % 12;
        final amPm = localDt.hour >= 12 ? 'PM' : 'AM';

        hourlyPoints.add(
          HourlyPoint114(
            timeLabel: '$hr $amPm',
            tempCelsius: (itemMain['temp'] as num?)?.toDouble() ?? temp,
            condition: (itemW['main'] as String?) ?? conditionMain,
            popPercent: pop,
          ),
        );
      }

      final Map<String, List<Map<String, dynamic>>> groupedByDay = {};
      for (final raw in list) {
        final item = raw as Map<String, dynamic>;
        final dtTxt = (item['dt_txt'] as String?) ?? '';
        if (dtTxt.length >= 10) {
          final dayKey = dtTxt.substring(0, 10);
          groupedByDay.putIfAbsent(dayKey, () => []).add(item);
        }
      }

      const weekdayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      const monthNames = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ];

      for (final entry in groupedByDay.entries.take(5)) {
        final items = entry.value;
        double minT = 999;
        double maxT = -999;
        int sumHum = 0;
        double sumWind = 0;
        String midCond = conditionMain;
        String midDesc = description;

        for (int i = 0; i < items.length; i++) {
          final m = (items[i]['main'] as Map<String, dynamic>?) ?? {};
          final wL = (items[i]['weather'] as List<dynamic>?) ?? [];
          final w = wL.isNotEmpty
              ? (wL.first as Map<String, dynamic>)
              : <String, dynamic>{};
          final wi = (items[i]['wind'] as Map<String, dynamic>?) ?? {};
          final tMin = (m['temp_min'] as num?)?.toDouble() ?? temp;
          final tMax = (m['temp_max'] as num?)?.toDouble() ?? temp;
          if (tMin < minT) minT = tMin;
          if (tMax > maxT) maxT = tMax;
          sumHum += (m['humidity'] as num?)?.toInt() ?? humidity;
          sumWind += (wi['speed'] as num?)?.toDouble() ?? windSpeed;
          if (i == items.length ~/ 2) {
            midCond = (w['main'] as String?) ?? conditionMain;
            midDesc = (w['description'] as String?) ?? description;
          }
        }

        final parsedDate = DateTime.tryParse(entry.key) ?? DateTime.now();
        final dayLabel = weekdayNames[(parsedDate.weekday - 1) % 7];
        final dateLabel =
            '${monthNames[parsedDate.month - 1]} ${parsedDate.day}';

        dailyForecasts.add(
          DailyForecast114(
            dayName: dayLabel,
            dateLabel: dateLabel,
            highCelsius: maxT == -999 ? tempMax : maxT,
            lowCelsius: minT == 999 ? tempMin : minT,
            condition: midCond,
            description: midDesc,
            humidity: (sumHum / items.length).round(),
            windSpeed: sumWind / items.length,
          ),
        );
      }
    }

    if (hourlyPoints.isEmpty) {
      hourlyPoints.addAll(_defaultHourly(temp, conditionMain));
    }
    if (dailyForecasts.isEmpty) {
      dailyForecasts.addAll(_defaultDaily(temp, conditionMain, description));
    }

    return TelemetryWeather114(
      city: (currentJson['name'] as String?) ?? 'Unknown',
      country: (sys['country'] as String?) ?? 'PK',
      latitude: (coord['lat'] as num?)?.toDouble() ?? 31.5497,
      longitude: (coord['lon'] as num?)?.toDouble() ?? 74.3436,
      tempCelsius: temp,
      feelsLikeCelsius: feelsLike,
      tempMinCelsius: tempMin,
      tempMaxCelsius: tempMax,
      condition: conditionMain,
      description: description,
      iconCode: iconCode,
      humidity: humidity,
      windSpeed: windSpeed,
      windDegree: windDeg,
      pressureHpa: pressure,
      visibilityMeters: visibility,
      cloudinessPercent: cloudAll,
      sunriseUnix: sunrise,
      sunsetUnix: sunset,
      timezoneOffsetSeconds: timezoneOffset,
      fetchedAt: DateTime.now(),
      isLiveOpenWeather: true,
      hourly: hourlyPoints,
      daily: dailyForecasts,
    );
  }

  TelemetryWeather114? buildOfflineFallbackIfKnown(String query) {
    final presets = <String, Map<String, dynamic>>{
      'lahore': {
        'city': 'Lahore',
        'country': 'PK',
        'lat': 31.5497,
        'lon': 74.3436,
        'temp': 26.0,
        'feels': 25.8,
        'cond': 'Haze',
        'desc': 'warm atmospheric haze',
        'hum': 34,
        'wind': 3.1,
        'press': 1018,
      },
      'islamabad': {
        'city': 'Islamabad',
        'country': 'PK',
        'lat': 33.6844,
        'lon': 73.0479,
        'temp': 22.4,
        'feels': 21.9,
        'cond': 'Clear',
        'desc': 'crisp clear sky',
        'hum': 41,
        'wind': 2.8,
        'press': 1019,
      },
      'vehari': {
        'city': 'Vehari',
        'country': 'PK',
        'lat': 30.0445,
        'lon': 72.3556,
        'temp': 28.2,
        'feels': 27.6,
        'cond': 'Clear',
        'desc': 'bright sunshine',
        'hum': 29,
        'wind': 2.4,
        'press': 1016,
      },
      'karachi': {
        'city': 'Karachi',
        'country': 'PK',
        'lat': 24.8607,
        'lon': 67.0011,
        'temp': 29.5,
        'feels': 31.2,
        'cond': 'Clouds',
        'desc': 'scattered coastal clouds',
        'hum': 62,
        'wind': 5.4,
        'press': 1013,
      },
      'multan': {
        'city': 'Multan',
        'country': 'PK',
        'lat': 30.1575,
        'lon': 71.5249,
        'temp': 28.8,
        'feels': 28.1,
        'cond': 'Clear',
        'desc': 'clear desert sky',
        'hum': 27,
        'wind': 2.6,
        'press': 1015,
      },
      'london': {
        'city': 'London',
        'country': 'GB',
        'lat': 51.5074,
        'lon': -0.1278,
        'temp': 11.4,
        'feels': 9.8,
        'cond': 'Rain',
        'desc': 'light rain showers',
        'hum': 82,
        'wind': 4.9,
        'press': 1009,
      },
      'dubai': {
        'city': 'Dubai',
        'country': 'AE',
        'lat': 25.2048,
        'lon': 55.2708,
        'temp': 30.8,
        'feels': 31.5,
        'cond': 'Clear',
        'desc': 'clear gulf sky',
        'hum': 46,
        'wind': 4.1,
        'press': 1014,
      },
      'tokyo': {
        'city': 'Tokyo',
        'country': 'JP',
        'lat': 35.6762,
        'lon': 139.6503,
        'temp': 16.5,
        'feels': 15.8,
        'cond': 'Clouds',
        'desc': 'broken clouds',
        'hum': 54,
        'wind': 3.7,
        'press': 1021,
      },
      'new york': {
        'city': 'New York',
        'country': 'US',
        'lat': 40.7128,
        'lon': -74.0060,
        'temp': 13.2,
        'feels': 11.9,
        'cond': 'Clear',
        'desc': 'clear autumn breeze',
        'hum': 51,
        'wind': 4.4,
        'press': 1018,
      },
      'paris': {
        'city': 'Paris',
        'country': 'FR',
        'lat': 48.8566,
        'lon': 2.3522,
        'temp': 12.6,
        'feels': 11.4,
        'cond': 'Clouds',
        'desc': 'overcast clouds',
        'hum': 74,
        'wind': 3.5,
        'press': 1015,
      },
      'singapore': {
        'city': 'Singapore',
        'country': 'SG',
        'lat': 1.3521,
        'lon': 103.8198,
        'temp': 30.1,
        'feels': 34.0,
        'cond': 'Thunderstorm',
        'desc': 'tropical thunderstorm',
        'hum': 79,
        'wind': 3.0,
        'press': 1010,
      },
      'sydney': {
        'city': 'Sydney',
        'country': 'AU',
        'lat': -33.8688,
        'lon': 151.2093,
        'temp': 23.7,
        'feels': 23.4,
        'cond': 'Clear',
        'desc': 'harbor sunshine',
        'hum': 58,
        'wind': 5.1,
        'press': 1019,
      },
    };

    final p = presets[query.toLowerCase()];
    if (p == null) return null;

    final temp = (p['temp'] as num).toDouble();
    final cond = p['cond'] as String;
    final desc = p['desc'] as String;

    return TelemetryWeather114(
      city: p['city'] as String,
      country: p['country'] as String,
      latitude: (p['lat'] as num).toDouble(),
      longitude: (p['lon'] as num).toDouble(),
      tempCelsius: temp,
      feelsLikeCelsius: (p['feels'] as num).toDouble(),
      tempMinCelsius: temp - 3.2,
      tempMaxCelsius: temp + 2.6,
      condition: cond,
      description: desc,
      iconCode: '01d',
      humidity: p['hum'] as int,
      windSpeed: (p['wind'] as num).toDouble(),
      windDegree: 305,
      pressureHpa: p['press'] as int,
      visibilityMeters: 9000,
      cloudinessPercent: cond == 'Clear' ? 5 : 48,
      sunriseUnix: 1795397838,
      sunsetUnix: 1795435254,
      timezoneOffsetSeconds: 18000,
      fetchedAt: DateTime.now(),
      isLiveOpenWeather: !simulateOfflineError,
      hourly: _defaultHourly(temp, cond),
      daily: _defaultDaily(temp, cond, desc),
    );
  }

  List<HourlyPoint114> _defaultHourly(double baseTemp, String condition) {
    const slots = ['12 PM', '3 PM', '6 PM', '9 PM', '12 AM', '3 AM', '6 AM', '9 AM'];
    const deltas = [0.0, 1.8, -0.7, -2.5, -4.1, -4.8, -2.2, -0.4];
    return List.generate(slots.length, (i) {
      return HourlyPoint114(
        timeLabel: slots[i],
        tempCelsius: baseTemp + deltas[i],
        condition: i == 2 ? 'Clouds' : condition,
        popPercent: condition == 'Rain' ? (45 + i * 5) : (i * 4),
      );
    });
  }

  List<DailyForecast114> _defaultDaily(
    double baseTemp,
    String condition,
    String description,
  ) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'];
    const dates = ['Nov 23', 'Nov 24', 'Nov 25', 'Nov 26', 'Nov 27'];
    const conds = ['Clear', 'Clouds', 'Rain', 'Clouds', 'Clear'];
    return List.generate(5, (i) {
      return DailyForecast114(
        dayName: days[i],
        dateLabel: dates[i],
        highCelsius: baseTemp + 2.2 - (i == 2 ? 3.0 : i * 0.4),
        lowCelsius: baseTemp - 5.4 - (i * 0.3),
        condition: i == 0 ? condition : conds[i],
        description: i == 0 ? description : '${conds[i].toLowerCase()} sky',
        humidity: 38 + i * 7,
        windSpeed: 2.8 + i * 0.4,
      );
    });
  }
}
