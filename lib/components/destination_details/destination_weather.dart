
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/weather_model.dart';
import '../../services/weather_service.dart';
import '../common/app_colors.dart';

class DestinationWeather extends StatefulWidget {
  final int destinationId;
  final String bestTime;

  const DestinationWeather({
    super.key,
    required this.destinationId,
    required this.bestTime,
  });

  @override
  State<DestinationWeather> createState() =>
      _DestinationWeatherState();
}

class _DestinationWeatherState
    extends State<DestinationWeather> {
  final WeatherService _weatherService = WeatherService();

  late Future<WeatherModel> _weatherFuture;

  @override
  void initState() {
    super.initState();
    _loadWeather();
  }

  void _loadWeather() {
    _weatherFuture = _weatherService.getDestinationWeather(
      widget.destinationId,
    );
  }

  @override
  void didUpdateWidget(covariant DestinationWeather oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.destinationId != widget.destinationId) {
      setState(() {
        _loadWeather();
      });
    }
  }

  String _getIconUrl(String icon) {
    return icon.startsWith('//') ? 'https:$icon' : icon;
  }

  Widget _buildForecast(WeatherModel weather) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '3-Day Forecast',
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 10),

        ...weather.forecast.map((day) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    day.date,
                    style: GoogleFonts.inter(fontSize: 11),
                  ),
                ),
                Image.network(
                  _getIconUrl(day.icon),
                  width: 30,
                  height: 30,
                  errorBuilder: (_, __, ___) =>
                      const Icon(Icons.cloud, size: 22),
                ),
                const SizedBox(width: 8),
                Text(
                  '${day.maxTemperature.toStringAsFixed(0)}° / '
                  '${day.minTemperature.toStringAsFixed(0)}°C',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<WeatherModel>(
      future: _weatherFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF4F4),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (snapshot.hasError) {
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF4F4),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.cloud_off_rounded,
                  color: AppColors.primary,
                  size: 30,
                ),
                const SizedBox(height: 8),
                Text(
                  'Unable to load weather information.',
                  style: GoogleFonts.inter(fontSize: 12),
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _loadWeather();
                    });
                  },
                  child: const Text('Try Again'),
                ),
              ],
            ),
          );
        }

        final weather = snapshot.data!;

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFEAF4F4),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Weather & Best Time to Visit',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),

              const SizedBox(height: 15),

              Row(
                children: [
                  Image.network(
                    _getIconUrl(weather.icon),
                    width: 48,
                    height: 48,
                    errorBuilder: (_, __, ___) =>
                        const Icon(
                          Icons.cloud,
                          size: 38,
                          color: AppColors.secondary,
                        ),
                  ),
                  const SizedBox(width: 12),

                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${weather.temperature.toStringAsFixed(1)}°C',
                        style: GoogleFonts.poppins(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                      Text(
                        weather.condition,
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 12),

              Text(
                'Feels like ${weather.feelsLike.toStringAsFixed(1)}°C',
                style: GoogleFonts.inter(
                  fontSize: 11,
                  color: Colors.grey.shade700,
                ),
              ),

              const SizedBox(height: 15),
              const Divider(color: Colors.white),
              const SizedBox(height: 8),

              Row(
                children: [
                  Expanded(
                    child: _weatherInfo(
                      Icons.water_drop_outlined,
                      '${weather.humidity}%',
                      'Humidity',
                    ),
                  ),
                  Expanded(
                    child: _weatherInfo(
                      Icons.air_rounded,
                      '${weather.windSpeed} km/h',
                      'Wind',
                    ),
                  ),
                  Expanded(
                    child: _weatherInfo(
                      Icons.umbrella_outlined,
                      '${weather.chanceOfRain}%',
                      'Rain chance',
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 15),
              const Divider(color: Colors.white),
              const SizedBox(height: 8),

              Row(
                children: [
                  const Icon(
                    Icons.calendar_month_outlined,
                    color: AppColors.primary,
                    size: 19,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Best Time To Visit',
                          style: GoogleFonts.inter(
                            fontSize: 10,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        Text(
                          widget.bestTime,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 15),
              const Divider(color: Colors.white),
              const SizedBox(height: 8),

              _buildForecast(weather),
            ],
          ),
        );
      },
    );
  }

  Widget _weatherInfo(
    IconData icon,
    String value,
    String label,
  ) {
    return Column(
      children: [
        Icon(icon, color: AppColors.primary, size: 20),
        const SizedBox(height: 5),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppColors.primary,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 10,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }
}
