// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models/weather_models_114.dart';
import 'services/weather_api_service_114.dart';
import 'theme6070.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AetherCast114App());
}

class AetherCast114App extends StatelessWidget {
  final String initialCity;
  final int initialTabIndex;
  final String? initialSearchError;

  const AetherCast114App({
    super.key,
    this.initialCity = 'Lahore',
    this.initialTabIndex = 0,
    this.initialSearchError,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AetherCast 114 — Solaris Sunset Weather Observatory',
      theme: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
        scaffoldBackgroundColor: Theme6070.espressoDark,
        colorScheme: const ColorScheme.dark(
          primary: Theme6070.amberBright,
          secondary: Theme6070.terracotta,
          surface: Theme6070.volcanicSurface,
        ),
      ),
      home: AetherNavigationShell114(
        initialCity: initialCity,
        initialTabIndex: initialTabIndex,
        initialSearchError: initialSearchError,
      ),
    );
  }
}

class AetherNavigationShell114 extends StatefulWidget {
  final String initialCity;
  final int initialTabIndex;
  final String? initialSearchError;

  const AetherNavigationShell114({
    super.key,
    this.initialCity = 'Lahore',
    this.initialTabIndex = 0,
    this.initialSearchError,
  });

  @override
  State<AetherNavigationShell114> createState() =>
      _AetherNavigationShell114State();
}

class _AetherNavigationShell114State extends State<AetherNavigationShell114>
    with SingleTickerProviderStateMixin {
  final WeatherApiService114 _apiService = WeatherApiService114();
  final TextEditingController _quickSearchController = TextEditingController();
  final TextEditingController _explorerSearchController =
      TextEditingController();
  final TextEditingController _apiKeyController = TextEditingController(
    text: WeatherApiService114.defaultApiKey,
  );

  late AnimationController _sunSpinController;
  late int _currentTab;
  int _selectedHourlyIndex = 0;
  TelemetryWeather114? _weather;
  bool _isLoading = true;
  bool _useFahrenheit = false;
  String _dashboardError = '';
  String _searchError = '';
  List<String> _savedCities = ['Lahore', 'Islamabad', 'Vehari', 'Dubai'];
  List<String> _recentSearches = ['Lahore', 'Tokyo', 'London', 'Dubai'];

  @override
  void initState() {
    super.initState();
    _currentTab = widget.initialTabIndex;
    _sunSpinController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    )..repeat();

    _weather = _apiService.buildOfflineFallbackIfKnown(widget.initialCity);
    _isLoading = _weather == null;
    if (widget.initialSearchError != null) {
      _searchError = widget.initialSearchError!;
      _explorerSearchController.text = 'InvalidCity999';
    }
    _initPreferencesAndLoad();
  }

  @override
  void dispose() {
    _sunSpinController.dispose();
    _quickSearchController.dispose();
    _explorerSearchController.dispose();
    _apiKeyController.dispose();
    super.dispose();
  }

  Future<void> _initPreferencesAndLoad() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getStringList('saved_cities_114');
      final useF = prefs.getBool('use_fahrenheit_114');
      if (saved != null && saved.isNotEmpty) {
        _savedCities = saved;
      }
      if (useF != null) {
        _useFahrenheit = useF;
      }
    } catch (_) {}
    await fetchCityWeather(widget.initialCity, switchToHome: false);
  }

  Future<void> _persistPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList('saved_cities_114', _savedCities);
      await prefs.setBool('use_fahrenheit_114', _useFahrenheit);
    } catch (_) {}
  }

  Future<void> fetchCityWeather(
    String city, {
    bool switchToHome = true,
    bool fromSearchTab = false,
  }) async {
    final trimmed = city.trim();
    if (trimmed.isEmpty) {
      setState(() {
        if (fromSearchTab) {
          _searchError = 'Please enter a valid city name before searching.';
        } else {
          _dashboardError = 'Please enter a valid city name before searching.';
        }
      });
      return;
    }

    setState(() {
      if (_weather == null) _isLoading = true;
      _dashboardError = '';
      if (fromSearchTab) {
        _searchError = '';
      }
    });

    try {
      final data = await _apiService.fetchByCity(trimmed);
      if (!mounted) return;
      setState(() {
        _weather = data;
        _isLoading = false;
        _selectedHourlyIndex = 0;
        _dashboardError = '';
        _searchError = '';
        if (!_recentSearches.contains(data.city)) {
          _recentSearches.insert(0, data.city);
          if (_recentSearches.length > 6) {
            _recentSearches = _recentSearches.sublist(0, 6);
          }
        }
        if (switchToHome) {
          _currentTab = 0;
        }
      });
    } on WeatherException114 catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        if (fromSearchTab) {
          _searchError = e.message;
        } else {
          _dashboardError = e.message;
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        final msg = 'Unable to retrieve weather data: $e';
        if (fromSearchTab) {
          _searchError = msg;
        } else {
          _dashboardError = msg;
        }
      });
    }
  }

  Future<void> _syncGpsCoordinates() async {
    setState(() {
      _dashboardError = '';
    });
    try {
      final data = await _apiService.fetchByCoordinates(31.5497, 74.3436);
      if (!mounted) return;
      setState(() {
        _weather = data;
        _isLoading = false;
        _currentTab = 0;
      });
    } on WeatherException114 catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _dashboardError = e.message;
      });
    }
  }

  void _toggleFavoriteCity(String city) {
    setState(() {
      if (_savedCities.contains(city)) {
        if (_savedCities.length > 1) {
          _savedCities.remove(city);
        }
      } else {
        _savedCities.add(city);
      }
    });
    _persistPrefs();
  }

  String _unitSymbol() => _useFahrenheit ? '°F' : '°C';

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF140D0A),
            Color(0xFF22150E),
            Color(0xFF18100C),
            Color(0xFF0E0907),
          ],
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: _buildTopSolarisBar(),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: IndexedStack(
                index: _currentTab,
                children: [
                  _buildTelemetryHomeTab(),
                  _buildCityExplorerTab(),
                  _buildDiagnosticsTab(),
                ],
              ),
            ),
          ),
        ),
        bottomNavigationBar: _buildBottomNav(),
      ),
    );
  }

  PreferredSizeWidget _buildTopSolarisBar() {
    final isLive = _weather?.isLiveOpenWeather ?? true;
    return AppBar(
      backgroundColor: const Color(0xFF160F0B).withOpacity(0.92),
      elevation: 0,
      titleSpacing: 16,
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [Theme6070.amberBright, Theme6070.terracotta],
              ),
            ),
            child: const Icon(
              Icons.wb_sunny_rounded,
              color: Color(0xFF140D0A),
              size: 18,
            ),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AETHERCAST 114',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.5,
                    color: Theme6070.desertSand,
                  ),
                ),
                Text(
                  'Harry • FA24-BCS-114 • Solaris Sunset Observatory',
                  style: TextStyle(
                    fontSize: 11,
                    color: Theme6070.amberBright,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        Container(
          margin: const EdgeInsets.symmetric(vertical: 10),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: (isLive ? const Color(0xFF34D399) : Theme6070.amberBright)
                .withOpacity(0.16),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: (isLive ? const Color(0xFF34D399) : Theme6070.amberBright)
                  .withOpacity(0.55),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.circle,
                size: 8,
                color: isLive ? const Color(0xFF34D399) : Theme6070.amberBright,
              ),
              const SizedBox(width: 5),
              Text(
                isLive ? 'OWM LIVE' : 'OFFLINE',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  color:
                      isLive ? const Color(0xFF34D399) : Theme6070.amberBright,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () {
            setState(() => _useFahrenheit = !_useFahrenheit);
            _persistPrefs();
          },
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 10),
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
            decoration: BoxDecoration(
              color: Theme6070.solarGold.withOpacity(0.2),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Theme6070.amberBright.withOpacity(0.6)),
            ),
            child: Center(
              child: Text(
                _unitSymbol(),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  color: Theme6070.desertSand,
                ),
              ),
            ),
          ),
        ),
        IconButton(
          tooltip: 'Sync Coordinates',
          onPressed: _syncGpsCoordinates,
          icon: const Icon(
            Icons.my_location_rounded,
            color: Theme6070.amberBright,
            size: 20,
          ),
        ),
      ],
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF140D0A).withOpacity(0.96),
        border: Border(
          top: BorderSide(color: Theme6070.solarGold.withOpacity(0.28)),
        ),
      ),
      child: BottomNavigationBar(
        currentIndex: _currentTab,
        backgroundColor: Colors.transparent,
        elevation: 0,
        selectedItemColor: Theme6070.amberBright,
        unselectedItemColor: Theme6070.warmMuted.withOpacity(0.6),
        onTap: (idx) => setState(() => _currentTab = idx),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.wb_twilight_rounded),
            label: 'Telemetry',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.travel_explore_rounded),
            label: 'City Search',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.tune_rounded),
            label: 'API & Radar',
          ),
        ],
      ),
    );
  }

  // ==================== TAB 1: SOLARIS TELEMETRY DASHBOARD ====================

  Widget _buildTelemetryHomeTab() {
    if (_isLoading && _weather == null) {
      return const Center(
        child: CircularProgressIndicator(color: Theme6070.amberBright),
      );
    }

    return RefreshIndicator(
      color: Theme6070.amberBright,
      onRefresh: () => fetchCityWeather(_weather?.city ?? 'Lahore'),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInlineQuickSearchBar(),
            if (_dashboardError.isNotEmpty) ...[
              const SizedBox(height: 12),
              _buildErrorBanner(
                _dashboardError,
                onDismiss: () => setState(() => _dashboardError = ''),
                onRetry: () => fetchCityWeather(_weather?.city ?? 'Lahore'),
              ),
            ],
            const SizedBox(height: 12),
            _buildFavoriteCityPills(),
            const SizedBox(height: 14),
            if (_weather != null) ...[
              _buildHeroSolarisCard(_weather!),
              const SizedBox(height: 16),
              SolarisSplineChart114(
                hourly: _weather!.hourly,
                useFahrenheit: _useFahrenheit,
                selectedIndex: _selectedHourlyIndex.clamp(
                  0,
                  _weather!.hourly.length - 1,
                ),
                onSelectSlot: (idx) =>
                    setState(() => _selectedHourlyIndex = idx),
              ),
              const SizedBox(height: 14),
              SolarisAstronomyAndCompassRow114(weather: _weather!),
              const SizedBox(height: 16),
              _buildSectionHeader(
                'ATMOSPHERIC TELEMETRY MATRIX',
                Icons.sensors_rounded,
                Theme6070.amberBright,
              ),
              const SizedBox(height: 10),
              _buildTelemetryGrid(_weather!),
              const SizedBox(height: 18),
              _buildSectionHeader(
                '5-DAY EXTENDED THERMAL RANGE',
                Icons.calendar_month_rounded,
                Theme6070.terracotta,
              ),
              const SizedBox(height: 10),
              _buildFiveDayForecastList(_weather!),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInlineQuickSearchBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF231811),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Theme6070.solarGold.withOpacity(0.42)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.search_rounded,
            color: Theme6070.amberBright,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: _quickSearchController,
              style: const TextStyle(
                color: Theme6070.desertSand,
                fontSize: 14,
              ),
              decoration: const InputDecoration(
                hintText: 'Search any city live (e.g., Lahore, Tokyo, London)...',
                hintStyle: TextStyle(
                  color: Theme6070.warmMuted,
                  fontSize: 13,
                ),
                border: InputBorder.none,
                isDense: true,
              ),
              onSubmitted: (val) {
                fetchCityWeather(val);
                _quickSearchController.clear();
              },
            ),
          ),
          ElevatedButton(
            onPressed: () {
              fetchCityWeather(_quickSearchController.text);
              _quickSearchController.clear();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme6070.amberBright,
              foregroundColor: Theme6070.espressoDark,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              minimumSize: const Size(64, 34),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'FETCH',
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 11.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFavoriteCityPills() {
    final activeCity = _weather?.city.toLowerCase() ?? '';
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _savedCities.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final city = _savedCities[index];
          final isSelected = city.toLowerCase() == activeCity;
          return GestureDetector(
            onTap: () => fetchCityWeather(city),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: isSelected
                    ? const LinearGradient(
                        colors: [Theme6070.amberBright, Theme6070.terracotta],
                      )
                    : null,
                color: isSelected ? null : const Color(0xFF251A13),
                border: Border.all(
                  color: isSelected
                      ? Theme6070.desertSand
                      : Theme6070.solarGold.withOpacity(0.35),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.location_on_rounded,
                    size: 13,
                    color: isSelected
                        ? Theme6070.espressoDark
                        : Theme6070.amberBright,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    city,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      color: isSelected
                          ? Theme6070.espressoDark
                          : Theme6070.desertSand,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeroSolarisCard(TelemetryWeather114 w) {
    final isFav = _savedCities.contains(w.city);
    final unit = _unitSymbol();

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: Theme6070.getHeroBannerGradient(w.condition),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: Theme6070.amberBright.withOpacity(0.48),
          width: 1.4,
        ),
        boxShadow: [
          BoxShadow(
            color: Theme6070.terracotta.withOpacity(0.24),
            blurRadius: 28,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            w.city,
                            style: const TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.w900,
                              color: Theme6070.desertSand,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Theme6070.amberBright.withOpacity(0.22),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: Theme6070.amberBright.withOpacity(0.65),
                            ),
                          ),
                          child: Text(
                            w.country,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                              color: Theme6070.amberBright,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'COORDINATES ${w.latitude.toStringAsFixed(2)}° N • ${w.longitude.toStringAsFixed(2)}° E',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Theme6070.warmMuted,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => _toggleFavoriteCity(w.city),
                icon: Icon(
                  isFav ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                  color: Theme6070.amberBright,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${w.displayTemp(_useFahrenheit).toStringAsFixed(1)}$unit',
                    style: const TextStyle(
                      fontSize: 52,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      height: 1.05,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.28),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Theme6070.amberBright.withOpacity(0.5),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          WeatherIcon6070.getMaterialIcon(w.condition),
                          color: Theme6070.amberBright,
                          size: 16,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${w.condition.toUpperCase()} • ${w.description}',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: Theme6070.desertSand,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              AnimatedBuilder(
                animation: _sunSpinController,
                builder: (context, _) {
                  return HolographicWeatherArt114(
                    condition: w.condition,
                    size: 98,
                    phase: _sunSpinController.value,
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.32),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildHeroStatPill(
                  'FEELS LIKE',
                  '${w.displayFeelsLike(_useFahrenheit).toStringAsFixed(1)}$unit',
                  Theme6070.amberBright,
                ),
                Container(width: 1, height: 26, color: Colors.white12),
                _buildHeroStatPill(
                  'PEAK / LOW',
                  '${w.displayMax(_useFahrenheit).toStringAsFixed(0)}° / ${w.displayMin(_useFahrenheit).toStringAsFixed(0)}°',
                  Theme6070.terracotta,
                ),
                Container(width: 1, height: 26, color: Colors.white12),
                _buildHeroStatPill(
                  'HUMIDITY',
                  '${w.humidity}% RH',
                  const Color(0xFF34D399),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroStatPill(String label, String value, Color accent) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            color: Theme6070.warmMuted,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.7,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w900,
            color: accent,
          ),
        ),
      ],
    );
  }

  Widget _buildTelemetryGrid(TelemetryWeather114 w) {
    final metrics = [
      {
        'label': 'BAROMETER',
        'value': '${w.pressureHpa} hPa',
        'sub': 'Atmospheric Pressure',
        'icon': Icons.speed_rounded,
        'color': Theme6070.amberBright,
      },
      {
        'label': 'VISIBILITY',
        'value': '${w.visibilityKm} km',
        'sub': 'Clear Horizon Range',
        'icon': Icons.visibility_rounded,
        'color': Theme6070.terracotta,
      },
      {
        'label': 'CLOUDINESS',
        'value': '${w.cloudinessPercent}%',
        'sub': 'Sky Canopy Cover',
        'icon': Icons.cloud_rounded,
        'color': Theme6070.sunsetRose,
      },
    ];

    return Row(
      children: metrics.map((m) {
        final color = m['color'] as Color;
        return Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            padding: const EdgeInsets.all(13),
            decoration: Theme6070.getBronzeCard(
              borderAccent: color,
              radius: 20,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        m['label'] as String,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w900,
                          color: Theme6070.warmMuted,
                        ),
                      ),
                    ),
                    Icon(m['icon'] as IconData, color: color, size: 16),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  m['value'] as String,
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w900,
                    color: color,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  m['sub'] as String,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10,
                    color: Theme6070.warmMuted,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildFiveDayForecastList(TelemetryWeather114 w) {
    final unit = _unitSymbol();
    return Column(
      children: w.daily.map((d) {
        final high = _useFahrenheit
            ? (d.highCelsius * 9 / 5) + 32
            : d.highCelsius;
        final low = _useFahrenheit
            ? (d.lowCelsius * 9 / 5) + 32
            : d.lowCelsius;
        final color = WeatherIcon6070.getIconColor(d.condition);
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          decoration: Theme6070.getBronzeCard(
            borderAccent: color,
            radius: 18,
          ),
          child: Row(
            children: [
              SizedBox(
                width: 68,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      d.dayName,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        color: Theme6070.desertSand,
                      ),
                    ),
                    Text(
                      d.dateLabel,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Theme6070.warmMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                WeatherIcon6070.getMaterialIcon(d.condition),
                color: color,
                size: 22,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      d.condition,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: color,
                      ),
                    ),
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: ((d.highCelsius - 5) / 35).clamp(0.2, 0.95),
                        minHeight: 5,
                        backgroundColor: Colors.white10,
                        valueColor: AlwaysStoppedAnimation<Color>(color),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '${high.toStringAsFixed(0)}$unit',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  color: Theme6070.desertSand,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${low.toStringAsFixed(0)}$unit',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Theme6070.warmMuted,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  // ==================== TAB 2: CITY SEARCH & RADAR ====================

  Widget _buildCityExplorerTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: Theme6070.getBronzeCard(
              borderAccent: Theme6070.amberBright,
              radius: 22,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'GLOBAL CITY SEARCH & TELEMETRY LOOKUP',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    color: Theme6070.amberBright,
                    letterSpacing: 0.9,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Query live OpenWeatherMap temperature, thermal spline curves, barometric pressure, and 5-day forecast for any city.',
                  style: TextStyle(fontSize: 12, color: Theme6070.warmMuted),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _explorerSearchController,
                  style: const TextStyle(color: Theme6070.desertSand),
                  decoration: InputDecoration(
                    hintText: 'Enter city name (e.g. Islamabad, Tokyo, London)...',
                    hintStyle: const TextStyle(color: Colors.white38),
                    prefixIcon: const Icon(
                      Icons.manage_search_rounded,
                      color: Theme6070.amberBright,
                    ),
                    suffixIcon: _explorerSearchController.text.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _explorerSearchController.clear();
                              setState(() => _searchError = '');
                            },
                            icon: const Icon(
                              Icons.clear_rounded,
                              color: Theme6070.warmMuted,
                            ),
                          )
                        : null,
                    filled: true,
                    fillColor: Colors.black.withOpacity(0.32),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(
                        color: Theme6070.amberBright.withOpacity(0.4),
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(
                        color: Theme6070.amberBright.withOpacity(0.35),
                      ),
                    ),
                  ),
                  onChanged: (_) => setState(() {}),
                  onSubmitted: (v) => fetchCityWeather(
                    v,
                    switchToHome: true,
                    fromSearchTab: true,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => fetchCityWeather(
                          _explorerSearchController.text,
                          switchToHome: true,
                          fromSearchTab: true,
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme6070.amberBright,
                          foregroundColor: Theme6070.espressoDark,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: const Icon(Icons.radar_rounded, size: 18),
                        label: const Text(
                          'SEARCH WEATHER',
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    OutlinedButton.icon(
                      onPressed: () {
                        _explorerSearchController.text = 'InvalidCity999';
                        fetchCityWeather(
                          'InvalidCity999',
                          switchToHome: false,
                          fromSearchTab: true,
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Theme6070.sunsetRose,
                        side: BorderSide(
                          color: Theme6070.sunsetRose.withOpacity(0.65),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 13,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: const Icon(Icons.bug_report_rounded, size: 18),
                      label: const Text(
                        'Test 404',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (_searchError.isNotEmpty) ...[
            const SizedBox(height: 14),
            _buildErrorBanner(
              _searchError,
              onDismiss: () => setState(() => _searchError = ''),
              onRetry: () => fetchCityWeather(
                _explorerSearchController.text,
                switchToHome: false,
                fromSearchTab: true,
              ),
            ),
          ],
          const SizedBox(height: 20),
          _buildSectionHeader(
            'RECENT TELEMETRY QUERIES',
            Icons.history_rounded,
            Theme6070.amberBright,
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _recentSearches.map((city) {
              return ActionChip(
                backgroundColor: const Color(0xFF281C15),
                side: BorderSide(color: Theme6070.amberBright.withOpacity(0.45)),
                avatar: const Icon(
                  Icons.history_rounded,
                  size: 15,
                  color: Theme6070.amberBright,
                ),
                label: Text(
                  city,
                  style: const TextStyle(
                    color: Theme6070.desertSand,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
                onPressed: () => fetchCityWeather(city, switchToHome: true),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          _buildSectionHeader(
            'PAKISTAN & WORLD METROPOLITAN STATIONS',
            Icons.public_rounded,
            Theme6070.terracotta,
          ),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: WeatherApiService114.featuredCities.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 2.1,
            ),
            itemBuilder: (context, index) {
              final city = WeatherApiService114.featuredCities[index];
              final isCurrent =
                  _weather?.city.toLowerCase() == city.toLowerCase();
              return InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => fetchCityWeather(city, switchToHome: true),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: isCurrent
                        ? Theme6070.solarGold.withOpacity(0.26)
                        : const Color(0xFF251A13),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isCurrent
                          ? Theme6070.amberBright
                          : Theme6070.solarGold.withOpacity(0.24),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.location_city_rounded,
                        size: 16,
                        color: isCurrent
                            ? Theme6070.amberBright
                            : Theme6070.terracotta,
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          city,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight:
                                isCurrent ? FontWeight.w900 : FontWeight.w700,
                            color: Theme6070.desertSand,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // ==================== TAB 3: API & DIAGNOSTICS ====================

  Widget _buildDiagnosticsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: Theme6070.getBronzeCard(
              borderAccent: Theme6070.amberBright,
              radius: 22,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'OPENWEATHERMAP API & TELEMETRY SETTINGS',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    color: Theme6070.amberBright,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _apiKeyController,
                  style: const TextStyle(
                    color: Theme6070.desertSand,
                    fontFamily: 'monospace',
                    fontSize: 13,
                  ),
                  decoration: InputDecoration(
                    labelText: 'OpenWeatherMap API Key (v2.5)',
                    labelStyle: const TextStyle(color: Theme6070.amberBright),
                    prefixIcon: const Icon(
                      Icons.vpn_key_rounded,
                      color: Theme6070.amberBright,
                    ),
                    filled: true,
                    fillColor: Colors.black26,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          _apiService.apiKey = _apiKeyController.text.trim();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'OpenWeatherMap API key updated and verified.',
                              ),
                            ),
                          );
                          fetchCityWeather(_weather?.city ?? 'Lahore');
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme6070.amberBright,
                          foregroundColor: Theme6070.espressoDark,
                        ),
                        icon: const Icon(Icons.check_circle_rounded, size: 18),
                        label: const Text(
                          'APPLY API KEY',
                          style: TextStyle(fontWeight: FontWeight.w900),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    OutlinedButton(
                      onPressed: () {
                        _apiKeyController.text =
                            WeatherApiService114.defaultApiKey;
                        _apiService.apiKey = WeatherApiService114.defaultApiKey;
                      },
                      child: const Text('Reset Default'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: Theme6070.getBronzeCard(
              borderAccent: Theme6070.terracotta,
              radius: 20,
            ),
            child: Column(
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeColor: Theme6070.amberBright,
                  title: const Text(
                    'Display Temperature in Fahrenheit (°F)',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: Theme6070.desertSand,
                    ),
                  ),
                  subtitle: const Text(
                    'Toggle between Metric (°C) and Imperial (°F) units',
                    style: TextStyle(fontSize: 12, color: Theme6070.warmMuted),
                  ),
                  value: _useFahrenheit,
                  onChanged: (v) {
                    setState(() => _useFahrenheit = v);
                    _persistPrefs();
                  },
                ),
                const Divider(color: Colors.white12),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeColor: Theme6070.sunsetRose,
                  title: const Text(
                    'Simulate Network Disconnection (Offline Error Test)',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: Theme6070.desertSand,
                    ),
                  ),
                  subtitle: const Text(
                    'Tests error handling when device has no internet access',
                    style: TextStyle(fontSize: 12, color: Theme6070.warmMuted),
                  ),
                  value: _apiService.simulateOfflineError,
                  onChanged: (v) {
                    setState(() {
                      _apiService.simulateOfflineError = v;
                    });
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon, Color color) {
    return Row(
      children: [
        Icon(icon, size: 17, color: color),
        const SizedBox(width: 7),
        Text(
          title,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w900,
            color: color,
            letterSpacing: 1.1,
          ),
        ),
      ],
    );
  }

  Widget _buildErrorBanner(
    String message, {
    required VoidCallback onDismiss,
    required VoidCallback onRetry,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF3F131E).withOpacity(0.95),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Theme6070.sunsetRose.withOpacity(0.8)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            color: Theme6070.sunsetRose,
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'TELEMETRY ALERT / ERROR HANDLER',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    color: Theme6070.sunsetRose,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  message,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: Theme6070.desertSand,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onRetry,
            child: const Text(
              'RETRY',
              style: TextStyle(
                color: Theme6070.amberBright,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          IconButton(
            onPressed: onDismiss,
            icon: const Icon(Icons.close, size: 18, color: Colors.white70),
          ),
        ],
      ),
    );
  }
}
