import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/trip_controller.dart';
import '../controllers/weather_controller.dart';
import '../core/constants/app_colors.dart';
import '../routes/app_routes.dart';

class ItineraryScreen extends StatelessWidget {
  final String? destination;
  ItineraryScreen({
    Key? key,
     this.destination = "EMPTY",
  }) : super(key: key);
  final trip    = Get.find<TripController>();
  final weather = Get.put(WeatherController());



  @override
  Widget build(BuildContext context) {
    final days = trip.generatedDays;

    return Scaffold(
      appBar: AppBar(
        // title: Obx(() => Text(
        //   trip.destination.value.isEmpty
        //       ? (trip.currentTrip.value?.destination ?? 'Itinerary')
        //       : trip.destination.value,
        // )),
        actions: [
          IconButton(
            icon: Icon(Icons.cloud_outlined),
            onPressed: () {
              final city = (destination?.isNotEmpty ?? false)
                  ? destination?.trim()
                  : (trip.destination.value.trim().isNotEmpty
                  ? trip.destination.value.trim()
                  : (trip.currentTrip.value?.destination.trim() ?? ''));
              weather.fetchWeather(city!);
              Get.toNamed(AppRoutes.weather);
            },
          ),
          IconButton(
            icon: Icon(Icons.chat_bubble_outline),
            onPressed: () => Get.toNamed(AppRoutes.chat),
          ),
        ],
      ),
      body: Obx(() {
        if (days.isEmpty && trip.currentTrip.value?.itinerary != null) {
          // Load from saved trip
          final saved = jsonDecode(
              trip.currentTrip.value!.itinerary!) as List;
          return _buildContent(saved, context);
        }
        if (days.isEmpty) {
          return Center(child: Text('No itinerary data'));
        }
        return _buildContent(days, context);
      }),
    );
  }

  Widget _buildContent(List days, BuildContext ctx) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        children: [
          // Budget summary card
          Obx(() => _BudgetCard(
            estimated: trip.estimatedCost.value,
            total: trip.budget.value,
          )),
          SizedBox(height: 16),
          // Day cards
          ...days.map((day) => _DayCard(day: day)).toList(),
          SizedBox(height: 16),
          // Packing + Safety

          Column(
            children: [
              Obx(() => _InfoCard(
                title: 'Packing',
                icon: Icons.backpack_outlined,
                items: trip.packingList.toList(),
              )),
              SizedBox(width: 12),
              Obx(() => _InfoCard(
                title: 'Safety Tips',
                icon: Icons.shield_outlined,
                items: trip.safetyTips.toList(),
              )),
            ],
          ),
          // Row(children: [
          //   Expanded(child: Obx(() => _InfoCard(
          //     title: 'Packing',
          //     icon: Icons.backpack_outlined,
          //     items: trip.packingList,
          //   ))),
          //   SizedBox(width: 12),
          //   Expanded(child: Obx(() => _InfoCard(
          //     title: 'Safety Tips',
          //     icon: Icons.shield_outlined,
          //     items: trip.safetyTips,
          //   ))),
          // ]),
          SizedBox(height: 20),
        ],
      ),
    );
  }
}

class _BudgetCard extends StatelessWidget {
  final double estimated, total;
  const _BudgetCard({required this.estimated, required this.total});
  @override
  Widget build(BuildContext context) {
    final pct = total > 0 ? (estimated / total).clamp(0.0, 1.0) : 0.0;
    return Card(
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Budget Usage',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                Text('Rs.${estimated.toStringAsFixed(0)} / Rs.${total.toStringAsFixed(0)}',
                    style: TextStyle(color: AppColors.primary)),
              ],
            ),
            SizedBox(height: 8),
            LinearProgressIndicator(
              value: pct,
              backgroundColor: AppColors.primaryLight,
              valueColor: AlwaysStoppedAnimation(AppColors.primary),
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
            ),
          ],
        ),
      ),
    );
  }
}

class _DayCard extends StatelessWidget {
  final dynamic day;
  const _DayCard({required this.day});
  @override
  Widget build(BuildContext context) {
    final activities = day['activities'] as List? ?? [];
    return Card(
      margin: EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.vertical(
                  top: Radius.circular(16)),
            ),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 10,vertical: 4),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),

                    color: AppColors.primary,
                  ),
                  child:
                  Text('Day : ${day['day']}',
                          style: TextStyle(color: Colors.white,
                              fontSize: 12, fontWeight: FontWeight.bold),
                ),),
                // CircleAvatar(
                //   radius: 14,
                //   backgroundColor: AppColors.primary,
                //   child: Text('Day : ${day['day']}',
                //       style: TextStyle(color: Colors.white,
                //           fontSize: 12, fontWeight: FontWeight.bold)),
                // ),
                SizedBox(width: 10),
                Flexible(
                  child: Text(day['title'] ?? 'Day ${day['day']}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontWeight: FontWeight.bold,
                          color: AppColors.primaryDark)),
                ),
              ],
            ),
          ),
          ...activities.map<Widget>((act) => ListTile(
            dense: true,
            leading: Icon(Icons.schedule,
                size: 18, color: AppColors.textGrey),
            title: Text(act['activity'] ?? '',
                style: TextStyle(fontSize: 13,
                    fontWeight: FontWeight.w500)),
            subtitle: Text(act['description'] ?? '',
                style: TextStyle(fontSize: 12)),
            trailing: Text(
              act['cost'] == 0 ? 'Free'
                  : 'Rs.${act['cost']}',
              style: TextStyle(color: AppColors.primary,
                  fontWeight: FontWeight.w500, fontSize: 12),
            ),
          )).toList(),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<String> items;
  const _InfoCard({required this.title, required this.icon,
    required this.items});
  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(icon, color: AppColors.primary, size: 20),
              SizedBox(width: 6),
              Text(title,
                  style: TextStyle(fontWeight: FontWeight.bold)),
            ]),
            SizedBox(height: 10),
            ...items.take(5).map((item) => Padding(
              padding: EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.check_circle,
                      color: AppColors.primary, size: 14),
                  SizedBox(width: 6),
                  Expanded(child: Text(item,
                      style: TextStyle(fontSize: 12))),
                ],
              ),
            )).toList(),
          ],
        ),
      ),
    );
  }
}
