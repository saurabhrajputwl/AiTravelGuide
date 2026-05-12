import 'package:get/get.dart';

import '../services/weather_services.dart';

// class WeatherController extends GetxController {
//   final _service = WeatherService();
//
//   final isLoading = false.obs;
//   final weatherData = Rxn<Map<String, dynamic>>();
//   final forecast = <Map<String, dynamic>>[].obs;
//
//   Future<void> fetchWeather(String city) async {
//     isLoading.value = true;
//     try {
//       final data = await _service.getWeather(city);
//       weatherData.value = data;
//       // Parse 5-day forecast list
//       forecast.value = (data['list'] as List)
//           .take(5)
//           .map((e) => {
//         'date': e['dt_txt'].toString().substring(0, 10),
//         'temp': e['main']['temp'].toDouble(),
//         'desc': e['weather'][0]['description'],
//         'icon': e['weather'][0]['main'],
//       })
//           .toList();
//     } catch (e) {
//       Get.snackbar('Weather Error', 'Could not load weather data');
//     } finally {
//       isLoading.value = false;
//     }
//   }
// }


import 'package:get/get.dart';
import '../services/weather_services.dart';

class WeatherController extends GetxController {
  final _service = WeatherService();

  final isLoading = false.obs;
  final weatherData = Rxn<Map<String, dynamic>>();
  final forecast = <Map<String, dynamic>>[].obs;

  // Future<void> fetchWeather(String city) async {
  //   if (city.trim().isEmpty) {
  //     Get.snackbar('Weather Error', 'City name is empty');
  //     return;
  //   }
  //
  //   isLoading.value = true;
  //
  //   try {
  //     final data = await _service.getWeather(city);
  //
  //     // Save raw response
  //     weatherData.value = data;
  //
  //     // Open-Meteo daily forecast structure:
  //     // data['daily']['time']
  //     // data['daily']['temperature_2m_max']
  //     // data['daily']['weather_code']
  //
  //     final daily = data['daily'];
  //
  //     if (daily == null) {
  //       throw Exception('Daily forecast not found');
  //     }
  //
  //     final List dates = daily['time'] ?? [];
  //     final List temps = daily['temperature_2m_max'] ?? [];
  //     final List codes = daily['weather_code'] ?? [];
  //
  //     forecast.value = List.generate(dates.length, (index) {
  //       return {
  //         'date': dates[index],
  //         'temp': (temps[index] as num).toDouble(),
  //         'desc': _getWeatherDescription(codes[index]),
  //         'icon': _getWeatherCondition(codes[index]),
  //       };
  //     });
  //   } catch (e) {
  //     print('Weather Error: $e');
  //     Get.snackbar(
  //       'Weather Error',
  //       'Could not load weather data',
  //       snackPosition: SnackPosition.BOTTOM,
  //     );
  //   } finally {
  //     isLoading.value = false;
  //   }
  // }
// Replace your fetchWeather() method in WeatherController.
// Open-Meteo returns:
// data['current']
// data['daily']
//
// NOT:
// data['list'] (that was for OpenWeatherMap)

  Future<void> fetchWeather(String city) async {
    isLoading.value = true;

    try {
      final data = await _service.getWeather(city);
      weatherData.value = data;

      final daily = data['daily'];

      if (daily == null) {
        throw Exception('No daily forecast data found');
      }

      final List dates = daily['time'];
      final List maxTemps = daily['temperature_2m_max'];
      final List weatherCodes = daily['weather_code'];

      forecast.value = List.generate(dates.length, (index) {
        return {
          'date': dates[index],
          'temp': (maxTemps[index] as num).toDouble(),
          'desc': _weatherDescription(weatherCodes[index]),
          'icon': _weatherMain(weatherCodes[index]),
        };
      });
    } catch (e) {
      print('Weather Error: $e');
      Get.snackbar(
        'Weather Error',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

// Convert Open-Meteo weather codes to readable descriptions
  String _weatherDescription(int code) {
    switch (code) {
      case 0:
        return 'Clear sky';
      case 1:
        return 'Mainly clear';
      case 2:
        return 'Partly cloudy';
      case 3:
        return 'Overcast';
      case 45:
      case 48:
        return 'Fog';
      case 51:
      case 53:
      case 55:
        return 'Drizzle';
      case 61:
      case 63:
      case 65:
        return 'Rain';
      case 71:
      case 73:
      case 75:
        return 'Snow';
      case 95:
        return 'Thunderstorm';
      default:
        return 'Unknown';
    }
  }

// Convert weather code to a "main" condition used by your icons
  String _weatherMain(int code) {
    switch (code) {
      case 0:
        return 'Clear';
      case 1:
      case 2:
      case 3:
        return 'Clouds';
      case 45:
      case 48:
        return 'Fog';
      case 51:
      case 53:
      case 55:
      case 61:
      case 63:
      case 65:
        return 'Rain';
      case 71:
      case 73:
      case 75:
        return 'Snow';
      case 95:
        return 'Thunderstorm';
      default:
        return 'Clouds';
    }
  }

  // Convert weather code to readable description
  String _getWeatherDescription(int code) {
    switch (code) {
      case 0:
        return 'Clear sky';
      case 1:
      case 2:
      case 3:
        return 'Partly cloudy';
      case 45:
      case 48:
        return 'Fog';
      case 51:
      case 53:
      case 55:
        return 'Drizzle';
      case 61:
      case 63:
      case 65:
        return 'Rain';
      case 71:
      case 73:
      case 75:
        return 'Snow';
      case 95:
        return 'Thunderstorm';
      default:
        return 'Unknown';
    }
  }

  // Convert weather code to icon key used in your UI
  String _getWeatherCondition(int code) {
    switch (code) {
      case 0:
        return 'Clear';
      case 1:
      case 2:
      case 3:
        return 'Clouds';
      case 45:
      case 48:
        return 'Fog';
      case 51:
      case 53:
      case 55:
        return 'Drizzle';
      case 61:
      case 63:
      case 65:
        return 'Rain';
      case 71:
      case 73:
      case 75:
        return 'Snow';
      case 95:
        return 'Thunderstorm';
      default:
        return 'Clouds';
    }
  }
}