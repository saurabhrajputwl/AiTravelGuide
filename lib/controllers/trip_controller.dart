import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/trip_models.dart';
import '../routes/app_routes.dart';
import '../services/firebase_services.dart';

import '../services/gemini_services.dart';
import 'auth.dart';

class TripController extends GetxController {
  final _gemini = GeminiService();
  final _firebase = FirebaseService();
  final _auth = Get.find<AuthController>();

  final trips = <TripModel>[].obs;
  final isGenerating = false.obs;
  final currentTrip = Rxn<TripModel>();
  final generatedDays = <dynamic>[].obs;
  final packingList = <String>[].obs;
  final safetyTips = <String>[].obs;
  final estimatedCost = 0.0.obs;

  // Form fields (observable)
  final destination = ''.obs;
  final budget = 0.0.obs;
  final travelStyle = 'Budget'.obs;
  final selectedInterests = <String>[].obs;
  Rxn<DateTime> startDate = Rxn<DateTime>();
  Rxn<DateTime> endDate = Rxn<DateTime>();

  @override
  void onInit() {
    super.onInit();
    loadTrips();
  }

  void loadTrips() {
    _firebase.getTrips(_auth.userId).listen((list) {
      trips.value = list;
    });
  }

  void toggleInterest(String interest) {
    if (selectedInterests.contains(interest)) {
      selectedInterests.remove(interest);
    } else {
      selectedInterests.add(interest);
    }
  }

  // ── Main: Generate itinerary with Gemini ─────────────
  Future<void> generateItinerary() async {
    print('this hitting');
    if (destination.isEmpty || startDate.value == null
        || endDate.value == null) {
      Get.snackbar('Error', 'Please fill all fields');
      return;
    }
    isGenerating.value = true;
    try {
      final trip = TripModel(
        userId: _auth.userId,
        destination: destination.value,
        startDate: startDate.value!,
        endDate: endDate.value!,
        budget: budget.value,
        interests: selectedInterests.toList(),
        travelStyle: travelStyle.value,
        createdAt: DateTime.now(),
      );

      // Call Gemini
      final result = await _gemini.generateItinerary(trip);

      // Parse result
      generatedDays.value = result['days'] ?? [];
      packingList.value = List<String>.from(result['packingList'] ?? []);
      safetyTips.value = List<String>.from(result['safetyTips'] ?? []);
      estimatedCost.value = (result['estimatedCost'] ?? 0).toDouble();

      // Save to Firestore
      final savedTrip = TripModel(
        userId: trip.userId,
        destination: trip.destination,
        startDate: trip.startDate,
        endDate: trip.endDate,
        budget: trip.budget,
        interests: trip.interests,
        travelStyle: trip.travelStyle,
        itinerary: jsonEncode(result['days']),
        packingList: packingList.join(','),
        safetyTips: safetyTips.join(','),
        estimatedCost: estimatedCost.value,
        createdAt: DateTime.now(),
      );
      await _firebase.saveTrip(savedTrip);

      // Get.toNamed('/itinerary');
      Get.toNamed(
        AppRoutes.itinerary,
        arguments: destination.value,
      );
    } catch (e,stackTrace) {
      print('Generate itinerary error: $e');

      String message = 'Failed to generate itinerary.';

      if (e.toString().contains('429')) {
        message =
        'API quota exceeded. Please wait a minute or enable billing.';
      } else if (e.toString().contains('404')) {
        message = 'Gemini model not found.';
      }

      Get.snackbar(
        'Error',
        message,
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 4),
        maxWidth: 400,
        margin: const EdgeInsets.all(12),
      );
    } finally {
      isGenerating.value = false;
    }
  }

  Future<void> deleteTrip(String tripId) async {
    await _firebase.deleteTrip(_auth.userId, tripId);
    Get.snackbar('Deleted', 'Trip removed successfully');
  }
}
