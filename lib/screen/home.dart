import 'package:ai_travelguide/controllers/auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/trip_controller.dart';
import '../core/constants/app_colors.dart';
import '../routes/app_routes.dart';

class HomeScreen extends StatelessWidget {
  final auth = Get.find<AuthController>();
  final trip = Get.put(TripController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Welcome To AI TravelGuide',
                style: TextStyle(fontSize: 14,
                    color: AppColors.textGrey)),
            Obx(() {
              final user = auth.user.value;

              // Prefer displayName if it exists and is not empty
              final displayName = user?.displayName?.trim();
              if (displayName != null && displayName.isNotEmpty) {
                return Text(
                  displayName,
                  style: const TextStyle(
                    fontSize: 18,
                    color: Colors.black,
                    fontStyle: FontStyle.italic,
                    // fontWeight: FontWeight.bold,
                  ),
                );
              }

              // Otherwise use the email username if available
              final email = user?.email?.trim();
              if (email != null && email.isNotEmpty) {
                return Text(
                  email.split('@').first,
                  style: const TextStyle(
                    fontStyle: FontStyle.italic,
                    fontSize: 18,
                    color: Colors.black,
                    // fontWeight: FontWeight.bold,
                  ),
                );
              }

              // Final fallback
              return const Text(
                'Traveler',
                style: TextStyle(
                  fontStyle: FontStyle.italic,
                  fontSize: 18,
                  color: Colors.black,
                  // fontWeight: FontWeight.bold,
                ),
              );
            }),
            // Obx(() => Text(
            //   auth.user.value?.displayName ??
            //       auth.user.value?.email?.split('@').first ??
            //       'Traveler',
            //   style: const TextStyle(
            //     fontSize: 18,
            //     color: Colors.black,
            //     fontWeight: FontWeight.bold,
            //   ),
            // )),
            // Obx(() => Text(
            //     auth.userName.value,
            //     // auth.userName,
            //     style: TextStyle(fontSize: 18,
            //         fontWeight: FontWeight.bold))),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: auth.signOut,
          )
        ],
      ),
      body: Obx(() {
        if (trip.trips.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.flight_takeoff,
                    size: 80, color: AppColors.primaryLight),
                SizedBox(height: 16),
                Text('No trips yet',
                    style: TextStyle(fontSize: 18,
                        color: AppColors.textGrey)),
                SizedBox(height: 8),
                Text('Plan your first AI-powered trip!',
                    style: TextStyle(color: AppColors.textGrey)),
              ],
            ),
          );
        }
        return ListView.builder(
          padding: EdgeInsets.all(16),
          itemCount: trip.trips.length,
          itemBuilder: (ctx, i) {
            final t = trip.trips[i];
            return Card(
              margin: EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: ListTile(
                contentPadding: EdgeInsets.all(16),
                leading: Container(
                  width: 48, height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.place,
                      color: AppColors.primary),
                ),
                title: Text(t.destination,
                    style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(
                  '${t.days} days · Rs.${t.budget.toStringAsFixed(0)}',
                  style: TextStyle(color: AppColors.textGrey),
                ),
                trailing: IconButton(
                  icon: Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () => trip.deleteTrip(t.id!),
                ),
                onTap: () {
                  trip.currentTrip.value = t;
                  // Get.toNamed(AppRoutes.itinerary);
                  Get.toNamed(
                    AppRoutes.itinerary,
                    arguments: t.destination,
                  );
                },
              ),
            );
          },
        );
      }),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.toNamed(AppRoutes.tripForm),
        backgroundColor: AppColors.primary,
        icon: Icon(Icons.add, color: Colors.white),
        label: Text('New Trip',
            style: TextStyle(color: Colors.white)),
      ),
    );
  }
}
