
class WeatherModel {
  final double temperature;
  final double feelsLike;
  final String condition;
  final String icon;
  final int humidity;
  final double windSpeed;
  final int chanceOfRain;
  final List<DailyForecast> forecast;

  WeatherModel({
    required this.temperature,
    required this.feelsLike,
    required this.condition,
    required this.icon,
    required this.humidity,
    required this.windSpeed,
    required this.chanceOfRain,
    required this.forecast,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    final current = json['weather']['current'];
    final forecastData =
        json['weather']['forecast']['forecastday'] as List;

    return WeatherModel(
      temperature: (current['temp_c'] as num).toDouble(),
      feelsLike: (current['feelslike_c'] as num).toDouble(),
      condition: current['condition']['text'],
      icon: current['condition']['icon'],
      humidity: current['humidity'],
      windSpeed: (current['wind_kph'] as num).toDouble(),
      chanceOfRain: current['chance_of_rain'],
      forecast: forecastData
          .map((item) => DailyForecast.fromJson(item))
          .toList(),
    );
  }
}

class DailyForecast {
  final String date;
  final double maxTemperature;
  final double minTemperature;
  final String condition;
  final String icon;
  final int chanceOfRain;

  DailyForecast({
    required this.date,
    required this.maxTemperature,
    required this.minTemperature,
    required this.condition,
    required this.icon,
    required this.chanceOfRain,
  });

  factory DailyForecast.fromJson(Map<String, dynamic> json) {
    final day = json['day'];

    return DailyForecast(
      date: json['date'],
      maxTemperature: (day['maxtemp_c'] as num).toDouble(),
      minTemperature: (day['mintemp_c'] as num).toDouble(),
      condition: day['condition']['text'],
      icon: day['condition']['icon'],
      chanceOfRain: day['daily_chance_of_rain'],
    );
  }
}
