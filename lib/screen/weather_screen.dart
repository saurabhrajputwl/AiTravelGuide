import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/weather_controller.dart';
import '../controllers/trip_controller.dart';
import '../core/constants/app_colors.dart';

class WeatherScreen extends StatelessWidget {
  final weather = Get.find<WeatherController>();
  final trip = Get.find<TripController>();

  final Map<String, IconData> weatherIcons = {
    'Clear': Icons.wb_sunny,
    'Clouds': Icons.cloud,
    'Rain': Icons.grain,
    'Drizzle': Icons.grain,
    'Thunderstorm': Icons.flash_on,
    'Snow': Icons.ac_unit,
    'Mist': Icons.blur_on,
    'Fog': Icons.blur_on,
    'Haze': Icons.blur_on,
  };

  IconData getIcon(String condition) =>
      weatherIcons[condition] ?? Icons.wb_cloudy;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Obx(() => Text(
          '${trip.destination.value.isNotEmpty
              ? trip.destination.value
              : trip.currentTrip.value?.destination ?? 'Weather'} Forecast',
        )),
        actions: [
          Obx(() => !weather.isLoading.value
              ? IconButton(
            icon: Icon(Icons.refresh),
            onPressed: () {
              final city = trip.destination.value.isNotEmpty
                  ? trip.destination.value
                  : trip.currentTrip.value?.destination ?? '';
              weather.fetchWeather(city);
            },
          )
              : Padding(
            padding: EdgeInsets.all(16),
            child: SizedBox(
              width: 20, height: 20,
              child: CircularProgressIndicator(
                  strokeWidth: 2, color: AppColors.primary),
            ),
          )),
        ],
      ),

      // Replace ONLY the body: Obx(() { ... })
// in your WeatherScreen with this updated code.
// Your old code was using OpenWeatherMap format:
// data['list'][0], current['main'], current['weather']...
// But Open-Meteo returns:
// data['current'] and data['daily'].

      body: Obx(() {
        if (weather.isLoading.value) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(color: AppColors.primary),
                SizedBox(height: 16),
                Text(
                  'Fetching weather data...',
                  style: TextStyle(color: AppColors.textGrey),
                ),
              ],
            ),
          );
        }

        if (weather.weatherData.value == null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.cloud_off,
                  size: 80,
                  color: AppColors.primaryLight,
                ),
                SizedBox(height: 16),
                Text(
                  'No weather data',
                  style: TextStyle(
                    fontSize: 18,
                    color: AppColors.textGrey,
                  ),
                ),
                SizedBox(height: 8),
                ElevatedButton.icon(
                  icon: Icon(Icons.refresh, color: Colors.white),
                  label: Text('Retry'),
                  onPressed: () {
                    final city = trip.destination.value.isNotEmpty
                        ? trip.destination.value
                        : trip.currentTrip.value?.destination ?? '';

                    if (city.isNotEmpty) {
                      weather.fetchWeather(city);
                    }
                  },
                ),
              ],
            ),
          );
        }

        final data = weather.weatherData.value!;

        // Open-Meteo current weather
        final current = data['current'];

        final temp =
        (current['temperature_2m'] ?? 0).toDouble();

        final feels =
        (current['apparent_temperature'] ?? 0).toDouble();

        final humidity =
            current['relative_humidity_2m'] ?? 0;

        final wind =
        (current['wind_speed_10m'] ?? 0).toDouble();

        // City name is stored by controller
        final city = trip.destination.value.isNotEmpty
            ? trip.destination.value
            : trip.currentTrip.value?.destination ?? 'Weather';

        // Convert WMO weather code to readable condition
        final weatherCode = current['weather_code'] ?? 0;

        String getCondition(int code) {
          if (code == 0) return 'Clear';
          if ([1, 2, 3].contains(code)) return 'Clouds';
          if ([45, 48].contains(code)) return 'Mist';
          if ([51, 53, 55, 56, 57].contains(code)) return 'Drizzle';
          if ([61, 63, 65, 66, 67, 80, 81, 82].contains(code)) return 'Rain';
          if ([71, 73, 75, 77, 85, 86].contains(code)) return 'Snow';
          if ([95, 96, 99].contains(code)) return 'Thunderstorm';
          return 'Clouds';
        }

        String getDescription(int code) {
          if (code == 0) return 'Clear sky';
          if (code == 1) return 'Mainly clear';
          if (code == 2) return 'Partly cloudy';
          if (code == 3) return 'Overcast';
          if ([61, 63, 65].contains(code)) return 'Rain';
          if ([95, 96, 99].contains(code)) return 'Thunderstorm';
          return getCondition(code);
        }

        final condition = getCondition(weatherCode);
        final desc = getDescription(weatherCode);

        return SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: Column(
            children: [
              // Current Weather Card
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            Text(
                              city,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              desc.toUpperCase(),
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ],
                        ),
                        Icon(
                          getIcon(condition),
                          color: Colors.white,
                          size: 64,
                        ),
                      ],
                    ),
                    SizedBox(height: 20),
                    Text(
                      '${temp.toStringAsFixed(1)}°C',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 56,
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                    SizedBox(height: 16),
                    Row(
                      mainAxisAlignment:
                      MainAxisAlignment.spaceAround,
                      children: [
                        _StatChip(
                          icon: Icons.thermostat,
                          label: 'Feels like',
                          value:
                          '${feels.toStringAsFixed(1)}°C',
                        ),
                        _StatChip(
                          icon:
                          Icons.water_drop_outlined,
                          label: 'Humidity',
                          value: '$humidity%',
                        ),
                        _StatChip(
                          icon: Icons.air,
                          label: 'Wind',
                          value:
                          '${wind.toStringAsFixed(1)} km/h',
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              SizedBox(height: 20),

              // Forecast
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '5-Day Forecast',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              SizedBox(height: 12),

              Column(
                children: weather.forecast.map((day) {
                  return Card(
                    margin: EdgeInsets.only(bottom: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius:
                      BorderRadius.circular(14),
                    ),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 90,
                            child: Text(
                              day['date'],
                              style: TextStyle(
                                fontWeight:
                                FontWeight.w500,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          Icon(
                            getIcon(day['icon']),
                            color: AppColors.primary,
                            size: 26,
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              (day['desc'] as String)
                                  .capitalize!,
                              style: TextStyle(
                                color:
                                AppColors.textGrey,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          Text(
                            '${(day['temp'] as double).toStringAsFixed(1)}°C',
                            style: TextStyle(
                              fontWeight:
                              FontWeight.bold,
                              color:
                              AppColors.primary,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),

              SizedBox(height: 20),

              _WeatherTipsCard(
                condition: condition,
                temp: temp,
              ),

              SizedBox(height: 20),
            ],
          ),
        );
      }),
      // body: Obx(() {
      //   if (weather.isLoading.value) {
      //     return Center(
      //       child: Column(
      //         mainAxisAlignment: MainAxisAlignment.center,
      //         children: [
      //           CircularProgressIndicator(color: AppColors.primary),
      //           SizedBox(height: 16),
      //           Text('Fetching weather data...',
      //               style: TextStyle(color: AppColors.textGrey)),
      //         ],
      //       ),
      //     );
      //   }
      //
      //   if (weather.weatherData.value == null) {
      //     return Center(
      //       child: Column(
      //         mainAxisAlignment: MainAxisAlignment.center,
      //         children: [
      //           Icon(Icons.cloud_off, size: 80, color: AppColors.primaryLight),
      //           SizedBox(height: 16),
      //           Text('No weather data', style: TextStyle(fontSize: 18,
      //               color: AppColors.textGrey)),
      //           SizedBox(height: 8),
      //           ElevatedButton.icon(
      //             icon: Icon(Icons.refresh, color: Colors.white),
      //             label: Text('Retry'),
      //             onPressed: () {
      //               final city = trip.destination.value.isNotEmpty
      //                   ? trip.destination.value
      //                   : trip.currentTrip.value?.destination ?? '';
      //               if (city.isNotEmpty) weather.fetchWeather(city);
      //             },
      //           ),
      //         ],
      //       ),
      //     );
      //   }
      //
      //   final data = weather.weatherData.value!;
      //   final current = data['list'][0];
      //   final temp = current['main']['temp'].toDouble();
      //   final feels = current['main']['feels_like'].toDouble();
      //   final humidity = current['main']['humidity'];
      //   final condition = current['weather'][0]['main'] as String;
      //   final desc = current['weather'][0]['description'] as String;
      //   final city = data['city']['name'] as String;
      //   final wind = current['wind']['speed'].toDouble();
      //
      //   return SingleChildScrollView(
      //     padding: EdgeInsets.all(16),
      //     child: Column(
      //       children: [
      //
      //         // ── Current Weather Card ──────────────────────────
      //         Container(
      //           width: double.infinity,
      //           padding: EdgeInsets.all(24),
      //           decoration: BoxDecoration(
      //             color: AppColors.primary,
      //             borderRadius: BorderRadius.circular(20),
      //           ),
      //           child: Column(
      //             children: [
      //               Row(
      //                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
      //                 children: [
      //                   Column(
      //                     crossAxisAlignment: CrossAxisAlignment.start,
      //                     children: [
      //                       Text(city, style: TextStyle(
      //                           color: Colors.white, fontSize: 22,
      //                           fontWeight: FontWeight.bold)),
      //                       SizedBox(height: 4),
      //                       Text(desc.toUpperCase(), style: TextStyle(
      //                           color: Colors.white70, fontSize: 12,
      //                           letterSpacing: 1.2)),
      //                     ],
      //                   ),
      //                   Icon(getIcon(condition),
      //                       color: Colors.white, size: 64),
      //                 ],
      //               ),
      //               SizedBox(height: 20),
      //               Text('${temp.toStringAsFixed(1)}°C',
      //                   style: TextStyle(color: Colors.white,
      //                       fontSize: 56, fontWeight: FontWeight.w300)),
      //               SizedBox(height: 16),
      //               // Stats Row
      //               Row(
      //                 mainAxisAlignment: MainAxisAlignment.spaceAround,
      //                 children: [
      //                   _StatChip(
      //                     icon: Icons.thermostat,
      //                     label: 'Feels like',
      //                     value: '${feels.toStringAsFixed(1)}°C',
      //                   ),
      //                   _StatChip(
      //                     icon: Icons.water_drop_outlined,
      //                     label: 'Humidity',
      //                     value: '$humidity%',
      //                   ),
      //                   _StatChip(
      //                     icon: Icons.air,
      //                     label: 'Wind',
      //                     value: '${wind.toStringAsFixed(1)} m/s',
      //                   ),
      //                 ],
      //               ),
      //             ],
      //           ),
      //         ),
      //
      //         SizedBox(height: 20),
      //
      //         // ── 5-Day Forecast ────────────────────────────────
      //         Align(
      //           alignment: Alignment.centerLeft,
      //           child: Text('5-Day Forecast',
      //               style: TextStyle(fontSize: 16,
      //                   fontWeight: FontWeight.bold)),
      //         ),
      //         SizedBox(height: 12),
      //
      //         Obx(() => Column(
      //           children: weather.forecast.map((day) {
      //             return Card(
      //               margin: EdgeInsets.only(bottom: 10),
      //               shape: RoundedRectangleBorder(
      //                   borderRadius: BorderRadius.circular(14)),
      //               child: Padding(
      //                 padding: EdgeInsets.symmetric(
      //                     horizontal: 16, vertical: 14),
      //                 child: Row(
      //                   children: [
      //                     // Date
      //                     SizedBox(
      //                       width: 80,
      //                       child: Text(day['date'],
      //                           style: TextStyle(
      //                               fontWeight: FontWeight.w500,
      //                               fontSize: 13)),
      //                     ),
      //                     // Icon
      //                     Icon(
      //                         getIcon(day['icon']),
      //                         color: AppColors.primary, size: 26),
      //                     SizedBox(width: 12),
      //                     // Description
      //                     Expanded(
      //                       child: Text(
      //                           (day['desc'] as String).capitalize!,
      //                           style: TextStyle(
      //                               color: AppColors.textGrey,
      //                               fontSize: 13)),
      //                     ),
      //                     // Temp
      //                     Text(
      //                       '${(day['temp'] as double).toStringAsFixed(1)}°C',
      //                       style: TextStyle(
      //                           fontWeight: FontWeight.bold,
      //                           color: AppColors.primary,
      //                           fontSize: 15),
      //                     ),
      //                   ],
      //                 ),
      //               ),
      //             );
      //           }).toList(),
      //         )),
      //
      //         SizedBox(height: 20),
      //
      //         // ── Travel Tips based on weather ─────────────────
      //         _WeatherTipsCard(condition: condition, temp: temp),
      //
      //         SizedBox(height: 20),
      //       ],
      //     ),
      //   );
      // }),
    );
  }
}

// ── Stat chip inside current weather card ──────────────────────
class _StatChip extends StatelessWidget {
  final IconData icon;
  final String label, value;
  const _StatChip({required this.icon, required this.label,
    required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70, size: 20),
        SizedBox(height: 4),
        Text(value, style: TextStyle(color: Colors.white,
            fontWeight: FontWeight.bold, fontSize: 14)),
        Text(label, style: TextStyle(color: Colors.white60,
            fontSize: 11)),
      ],
    );
  }
}

// ── Smart packing tips based on weather condition ──────────────
class _WeatherTipsCard extends StatelessWidget {
  final String condition;
  final double temp;
  const _WeatherTipsCard({required this.condition, required this.temp});

  List<String> get tips {
    final list = <String>[];
    if (condition == 'Rain' || condition == 'Drizzle' ||
        condition == 'Thunderstorm') {
      list.addAll([
        'Carry a compact umbrella or raincoat',
        'Wear waterproof footwear',
        'Keep electronics in waterproof bags',
      ]);
    } else if (condition == 'Clear' && temp > 30) {
      list.addAll([
        'Apply SPF 50+ sunscreen before going out',
        'Carry a water bottle — stay hydrated',
        'Wear light, breathable cotton clothes',
      ]);
    } else if (condition == 'Clouds') {
      list.addAll([
        'Light jacket recommended for evenings',
        'Good day for outdoor sightseeing',
        'UV rays still present — carry sunscreen',
      ]);
    } else if (temp < 15) {
      list.addAll([
        'Pack warm layers and a jacket',
        'Gloves and a scarf recommended',
        'Hot beverages available at most cafes',
      ]);
    } else {
      list.addAll([
        'Comfortable weather for travel',
        'Carry light layers for evenings',
        'Great conditions for outdoor activities',
      ]);
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(Icons.tips_and_updates_outlined,
                  color: AppColors.primary, size: 20),
              SizedBox(width: 8),
              Text('Weather Tips',
                  style: TextStyle(fontWeight: FontWeight.bold,
                      fontSize: 15)),
            ]),
            SizedBox(height: 12),
            ...tips.map((tip) => Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.check_circle,
                      color: AppColors.primary, size: 16),
                  SizedBox(width: 8),
                  Expanded(child: Text(tip,
                      style: TextStyle(fontSize: 13,
                          color: AppColors.textGrey))),
                ],
              ),
            )).toList(),
          ],
        ),
      ),
    );
  }
}