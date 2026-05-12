import 'package:ai_travelguide/controllers/auth.dart';
import 'package:ai_travelguide/screen/chat_screen.dart';
import 'package:ai_travelguide/screen/home.dart';
import 'package:ai_travelguide/screen/itinary_screen.dart';
import 'package:ai_travelguide/screen/login_screen.dart';
import 'package:ai_travelguide/screen/trip_form_screen.dart';
import 'package:ai_travelguide/screen/weather_screen.dart';
import 'package:get/get.dart';

import '../controllers/trip_controller.dart';
import '../controllers/weather_controller.dart';

class AppRoutes {
  // static const splash    = '/';
  // static const login     = '/login';
  static const login     = '/';
  static const home      = '/home';
  static const tripForm  = '/trip-form';
  static const itinerary = '/itinerary';
  static const weather   = '/weather';
  static const chat      = '/chat';

  static final pages = [
    // GetPage(name: splash,    page: () => SplashScreen()),
    GetPage(name: login,     page: () => LoginScreen()),
    GetPage(name: home,      page: () => HomeScreen()),
    GetPage(name: tripForm,  page: () => TripFormScreen()),
    // GetPage(name: itinerary, page: () => ItineraryScreen()),
    GetPage(
      name: itinerary,
      page: () => ItineraryScreen(
        destination: Get.arguments as String,
      ),
    ),
    GetPage(name: weather,   page: () => WeatherScreen()),
    GetPage(name: chat,      page: () => ChatScreen()),
  ];

  static final bindings = [
    BindingsBuilder(() {
      Get.put(AuthController());
      Get.lazyPut(() => TripController());
      Get.lazyPut(() => WeatherController());
    })
  ];
}
