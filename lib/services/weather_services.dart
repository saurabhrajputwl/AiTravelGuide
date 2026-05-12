import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/constants/api_keys.dart';

// class WeatherService {
//   static const _base = 'https://api.openweathermap.org/data/2.5';
//
//   Future<Map<String, dynamic>> getWeather(String city) async {
//     final res = await http.get(Uri.parse(
//       '$_base/forecast?q=$city&appid=${ApiKeys.openWeather}'
//           '&units=metric&cnt=5',
//     ));
//     if (res.statusCode == 200) return jsonDecode(res.body);
//     throw Exception('Weather fetch failed');
//   }
// }


// Replace your WeatherService with this improved version.
// It handles city names like:
// "Paris"
// "Paris, France"
// "New York"
// "Goa, India"

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/constants/api_keys.dart';

class WeatherService {
  // Step 1: Convert city/state/country name to coordinates
  Future<Map<String, dynamic>> _getCoordinates(String place) async {
    final geoUrl =
        'https://api.geoapify.com/v1/geocode/search'
        '?text=${Uri.encodeComponent(place)}'
        '&limit=1'
        '&apiKey=${ApiKeys.geoapify}';

    print('Geo URL: $geoUrl');

    final geoRes = await http.get(Uri.parse(geoUrl));

    print('Geo Status: ${geoRes.statusCode}');
    print('Geo Body: ${geoRes.body}');

    if (geoRes.statusCode != 200) {
      throw Exception('Geocoding failed');
    }

    final geoData = jsonDecode(geoRes.body);

    if (geoData['features'] == null ||
        (geoData['features'] as List).isEmpty) {
      throw Exception('Location not found');
    }

    final props = geoData['features'][0]['properties'];

    return {
      'lat': props['lat'],
      'lon': props['lon'],
      'name': props['formatted'],
    };
  }

  // Step 2: Fetch weather using Open-Meteo
  Future<Map<String, dynamic>> getWeather(String place) async {
    final coords = await _getCoordinates(place);

    final lat = coords['lat'];
    final lon = coords['lon'];
    final locationName = coords['name'];

    final weatherUrl =
        'https://api.open-meteo.com/v1/forecast'
        '?latitude=$lat'
        '&longitude=$lon'
        '&current=temperature_2m,apparent_temperature,relative_humidity_2m,wind_speed_10m,weather_code'
        '&daily=weather_code,temperature_2m_max,temperature_2m_min'
        '&timezone=auto';

    print('Weather URL: $weatherUrl');

    final res = await http.get(Uri.parse(weatherUrl));

    print('Weather Status: ${res.statusCode}');
    print('Weather Body: ${res.body}');

    if (res.statusCode != 200) {
      // throw Exception('Weather fetch failed');
    }

    final data = jsonDecode(res.body);
    data['location_name'] = locationName;
    return data;
  }
}