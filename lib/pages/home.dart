import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:http/http.dart' as http;
import 'profile.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  String locationText = 'Cirebon, Jawa Barat, Indonesia';
  String descriptionText = 'Low of 23 degrees, very clear skies.';
  int temperatureC = 30;

  List<Map<String, dynamic>> hourlyEntries = [
    {'time': '17:00', 'icon': FontAwesomeIcons.solidSun, 'temp': '30°'},
    {'time': '17:30', 'icon': FontAwesomeIcons.solidSun, 'temp': '30°'},
    {'time': '18:00', 'icon': FontAwesomeIcons.solidSun, 'temp': '30°'},
    {'time': '18:30', 'icon': FontAwesomeIcons.solidMoon, 'temp': '29°'},
    {'time': '19:00', 'icon': FontAwesomeIcons.solidMoon, 'temp': '28°'},
    {'time': '19:30', 'icon': FontAwesomeIcons.solidMoon, 'temp': '28°'},
    {'time': '20:00', 'icon': FontAwesomeIcons.solidMoon, 'temp': '27°'},
    {'time': '20:30', 'icon': FontAwesomeIcons.solidMoon, 'temp': '27°'},
  ];

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();

    fetchWeatherForCirebon();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Widget _hourTile(String time, IconData icon, String temp) {
    return Container(
      width: 78,
      margin: const EdgeInsets.symmetric(horizontal: 6),
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.14),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 6,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            time,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
          const SizedBox(height: 8),
          FaIcon(icon, color: Colors.white70, size: 18),
          const SizedBox(height: 8),
          Text(temp, style: const TextStyle(color: Colors.white70)),
        ],
      ),
    );
  }

  Widget _dayRow(
    String day,
    IconData icon,
    String high,
    String low, {
    bool highlight = false,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: highlight ? const Color(0xFFF0F7FF) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              day,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ),
          FaIcon(icon, size: 18, color: Colors.orangeAccent),
          const SizedBox(width: 12),
          Text(high, style: const TextStyle(fontSize: 15)),
          const SizedBox(width: 8),
          Text(low, style: const TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  ClipperPath _waveClipper() => ClipperPath();

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    final animatedGradient = AnimatedBuilder(
      animation: _ctrl,
      builder: (context, child) {
        final t = _ctrl.value;
        final c1 = Color.lerp(
          const Color(0xFF8FB9FF),
          const Color(0xFF9EC9FF),
          sin(t * pi * 2) * 0.5 + 0.5,
        )!;
        final c2 = Color.lerp(
          const Color(0xFFCAE6FF),
          const Color(0xFFFFFFFF),
          cos(t * pi * 2) * 0.4 + 0.6,
        )!;
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [c1, c2],
            ),
          ),
        );
      },
    );

    return Scaffold(
      backgroundColor: const Color(0xFFEAF2FF),
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(child: animatedGradient),

            Positioned(
              left: 0,
              right: 0,
              bottom: size.height * 0.45,
              child: Opacity(
                opacity: 0.95,
                child: Image.asset(
                  'lib/img/skyline.png',
                  height: 180,
                  fit: BoxFit.cover,
                ),
              ),
            ),

            ...List.generate(3, (i) {
              // positions vary
              final baseLeft = [30.0, 140.0, 260.0][i];
              final top = [40.0, 80.0, 20.0][i];
              return AnimatedBuilder(
                animation: _ctrl,
                builder: (context, child) {
                  final dx = sin((_ctrl.value * 2 * pi) + i) * 10;
                  final dy = cos((_ctrl.value * 2 * pi * (0.5 + i * 0.2))) * 6;
                  return Positioned(
                    left: baseLeft + dx,
                    top: top + dy,
                    child: Opacity(
                      opacity: 0.95,
                      child: SizedBox(
                        width: i == 1 ? 72 : 54,
                        child: Image.network(
                          i == 1 ? 'lib/img/cloud.png' : 'lib/img/ballon.png',
                          height: i == 1 ? 40 : 46,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  );
                },
              );
            }),

            SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 8),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: Stack(
                      children: [
                        Positioned(
                          right: 0,
                          top: 6,
                          child: InkWell(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const ProfilePage(),
                                ),
                              );
                            },
                            borderRadius: BorderRadius.circular(30),
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.14),
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.04),
                                    blurRadius: 8,
                                  ),
                                ],
                              ),
                              child: const FaIcon(
                                FontAwesomeIcons.user,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                        ),

                        Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const SizedBox(height: 12),

                            AnimatedBuilder(
                              animation: _ctrl,
                              builder: (context, child) {
                                final scale =
                                    1 + sin(_ctrl.value * 2 * pi) * 0.04;
                                return Transform.scale(
                                  scale: scale,
                                  child: Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.orange.withOpacity(
                                            0.18,
                                          ),
                                          blurRadius: 40,
                                          spreadRadius: 8,
                                        ),
                                      ],
                                    ),
                                    child: FaIcon(
                                      _chooseMainIconFromDesc(),
                                      color: Colors.orangeAccent,
                                      size: 104,
                                    ),
                                  ),
                                );
                              },
                            ),

                            const SizedBox(height: 10),

                            Text(
                              '${temperatureC}°C',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 60,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),

                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.location_on_outlined,
                                  color: Colors.white70,
                                  size: 16,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  locationText,
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 8),
                            Text(
                              descriptionText,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                              ),
                            ),

                            const SizedBox(height: 22),

                            SizedBox(
                              height: 110,
                              child: ListView(
                                scrollDirection: Axis.horizontal,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                ),
                                children: hourlyEntries
                                    .map(
                                      (e) => _hourTile(
                                        e['time'] as String,
                                        e['icon'] as IconData,
                                        e['temp'] as String,
                                      ),
                                    )
                                    .toList(),
                              ),
                            ),

                            const SizedBox(height: 14),
                          ],
                        ),
                      ],
                    ),
                  ),

                  SizedBox(
                    height: 48,
                    width: double.infinity,
                    child: ClipPath(
                      clipper: _waveClipper(),
                      child: Container(color: Colors.white),
                    ),
                  ),

                  Container(
                    width: double.infinity,
                    color: Colors.white,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 18,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Cuaca Hari ini",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            "Almost equal to today",
                            style: TextStyle(
                              color: Colors.black54,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 18),

                          _dayRow(
                            'Yesterday',
                            FontAwesomeIcons.solidSun,
                            '34°',
                            '27°',
                          ),
                          _dayRow(
                            'Today',
                            FontAwesomeIcons.solidSun,
                            '34°',
                            '27°',
                          ),
                          _dayRow(
                            'Monday',
                            FontAwesomeIcons.cloudSun,
                            '34°',
                            '27°',
                          ),
                          _dayRow(
                            'Tuesday',
                            FontAwesomeIcons.cloudMoon,
                            '34°',
                            '27°',
                          ),
                          _dayRow(
                            'Wednesday',
                            FontAwesomeIcons.cloud,
                            '34°',
                            '27°',
                          ),

                          const SizedBox(height: 30),

                          const Center(
                            child: Text(
                              'Developer By Syafiq Bamazruk',
                              style: TextStyle(
                                color: Colors.black45,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          const SizedBox(height: 30),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> fetchWeatherForCirebon() async {
    try {
      const lat = -6.7324;
      const lon = 108.5524;

      final uri = Uri.parse(
        'https://api.open-meteo.com/v1/forecast?latitude=$lat&longitude=$lon&current_weather=true&hourly=temperature_2m,weathercode&timezone=Asia%2FJakarta',
      );

      final resp = await http.get(uri).timeout(const Duration(seconds: 10));
      if (resp.statusCode != 200) {
        setState(() {
          descriptionText = 'Unable to load weather (HTTP ${resp.statusCode})';
        });
        return;
      }

      final Map<String, dynamic> body = json.decode(resp.body);

      final current = body['current_weather'];
      if (current == null) {
        setState(() {
          descriptionText = 'No current weather available';
        });
        return;
      }

      final num temp = current['temperature'] ?? temperatureC;
      final String currentTime = current['time'] ?? '';
      final int weathercode = (current['weathercode'] ?? 0) as int;

      List<String> times = [];
      List<dynamic> temps = [];
      List<dynamic> weathercodes = [];

      if (body['hourly'] != null) {
        times = List<String>.from(body['hourly']['time'] ?? []);
        temps = List<dynamic>.from(body['hourly']['temperature_2m'] ?? []);
        if (body['hourly']['weathercode'] != null) {
          weathercodes = List<dynamic>.from(body['hourly']['weathercode']);
        }
      }

      int startIndex = 0;
      if (times.isNotEmpty && currentTime.isNotEmpty) {
        startIndex = times.indexOf(currentTime);
        if (startIndex < 0) startIndex = 0;
      }

      final nextEntries = <Map<String, dynamic>>[];
      final int max = min(times.length, startIndex + 8);
      for (int i = startIndex; i < max; i++) {
        final rawT = times[i];
        String hourLabel = rawT.contains('T')
            ? rawT.split('T')[1].substring(0, 5)
            : rawT;
        final num thisTemp = temps.isNotEmpty ? (temps[i] as num) : temp;
        final int thisCode = (weathercodes.isNotEmpty
            ? (weathercodes[i] as int)
            : weathercode);
        nextEntries.add({
          'time': hourLabel,
          'icon': _mapWeatherCodeToIcon(thisCode),
          'temp': '${thisTemp.round()}°',
        });
      }

      if (nextEntries.isEmpty) {
        nextEntries.add({
          'time': currentTime.contains('T')
              ? currentTime.split('T')[1].substring(0, 5)
              : currentTime,
          'icon': _mapWeatherCodeToIcon(weathercode),
          'temp': '${temp.round()}°',
        });
      }

      final String desc = _mapWeatherCodeToDescription(weathercode);

      setState(() {
        temperatureC = temp.round();
        descriptionText = desc;
        hourlyEntries = nextEntries;
      });
    } catch (e) {
      setState(() {
        descriptionText = 'Could not load weather data';
      });
    }
  }

  IconData _chooseMainIconFromDesc() {
    final lower = descriptionText.toLowerCase();
    if (lower.contains('clear') ||
        lower.contains('sun') ||
        lower.contains('cerah')) {
      return FontAwesomeIcons.solidSun;
    } else if (lower.contains('cloud') || lower.contains('awan')) {
      return FontAwesomeIcons.cloud;
    } else if (lower.contains('rain') || lower.contains('hujan')) {
      return FontAwesomeIcons.cloudRain;
    } else if (lower.contains('thunder') || lower.contains('petir')) {
      return FontAwesomeIcons.cloudBolt;
    } else {
      return FontAwesomeIcons.solidSun;
    }
  }

  IconData _mapWeatherCodeToIcon(int code) {
    if (code == 0) return FontAwesomeIcons.solidSun;
    if (code == 1 || code == 2 || code == 3) {
      return FontAwesomeIcons.cloudSun;
    }
    if (code == 45 || code == 48) return FontAwesomeIcons.smog;
    if (code == 51 || code == 53 || code == 55)
      return FontAwesomeIcons.cloudRain;
    if (code == 61 || code == 63 || code == 65)
      return FontAwesomeIcons.cloudShowersHeavy;
    if (code == 71 || code == 73 || code == 75 || code == 77)
      return FontAwesomeIcons.snowflake; // snow
    if (code == 80 || code == 81 || code == 82)
      return FontAwesomeIcons.cloudShowersHeavy;
    if (code == 95 || code == 96 || code == 99)
      return FontAwesomeIcons.cloudBolt;
    return FontAwesomeIcons.cloud;
  }

  String _mapWeatherCodeToDescription(int code) {
    if (code == 0) return 'Langit cerah';
    if (code == 1) return 'Sangat Cerah';
    if (code == 2) return 'Berawan sebagian';
    if (code == 3) return 'Mendung';
    if (code == 45 || code == 48) return 'Berkabut';
    if (code == 51 || code == 53 || code == 55) return 'Gerimis ringan';
    if (code == 61 || code == 63 || code == 65) return 'Hujan';
    if (code == 71 || code == 73 || code == 75 || code == 77) return 'Salju';
    if (code == 80 || code == 81 || code == 82) return 'Badai';
    if (code == 95 || code == 96 || code == 99) return 'Badai Petir';
    return 'Kondisi saat ini';
  }
}

class ClipperPath extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final Path path = Path();
    path.moveTo(0, 12);
    path.cubicTo(
      size.width * 0.25,
      0,
      size.width * 0.35,
      28,
      size.width * 0.5,
      28,
    );
    path.cubicTo(size.width * 0.7, 28, size.width * 0.78, 4, size.width, 12);
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
