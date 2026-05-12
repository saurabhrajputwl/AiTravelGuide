import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../controllers/trip_controller.dart';
import '../core/constants/app_colors.dart';

class TripFormScreen extends StatelessWidget {
  final ctrl = Get.find<TripController>();
  final destCtrl   = TextEditingController();
  final budgetCtrl = TextEditingController();

  final List<String> interests = [
    'Beaches', 'Adventure', 'Food', 'Culture',
    'Nature', 'Nightlife', 'Shopping', 'History',
  ];
  final List<String> styles = ['Budget', 'Comfort', 'Luxury'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Plan New Trip')),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Destination
            Text('Destination',
                style: TextStyle(fontWeight: FontWeight.w600)),
            SizedBox(height: 8),
            TextField(
              controller: destCtrl,
              onChanged: (v) => ctrl.destination.value = v,
              decoration: InputDecoration(
                hintText: 'e.g. Goa, India',
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
            ),
            SizedBox(height: 20),

            // Date Range
            Text('Travel Dates',
                style: TextStyle(fontWeight: FontWeight.w600)),
            SizedBox(height: 8),
            Row(children: [
              Expanded(
                child: Obx(() => OutlinedButton.icon(
                  icon: Icon(Icons.calendar_today, size: 16),
                  label: Text(ctrl.startDate.value == null
                      ? 'Start Date'
                      : DateFormat('dd MMM').format(ctrl.startDate.value!)),
                  onPressed: () async {
                    final d = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(Duration(days: 365)),
                    );
                    if (d != null) ctrl.startDate.value = d;
                  },
                )),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Obx(() => OutlinedButton.icon(
                  icon: Icon(Icons.calendar_today, size: 16),
                  label: Text(ctrl.endDate.value == null
                      ? 'End Date'
                      : DateFormat('dd MMM').format(ctrl.endDate.value!)),
                  onPressed: () async {
                    final d = await showDatePicker(
                      context: context,
                      initialDate: ctrl.startDate.value ?? DateTime.now(),
                      firstDate: ctrl.startDate.value ?? DateTime.now(),
                      lastDate: DateTime.now().add(Duration(days: 365)),
                    );
                    if (d != null) ctrl.endDate.value = d;
                  },
                )),
              ),
            ]),
            SizedBox(height: 20),

            // Budget
            Text('Budget (Rs.)',
                style: TextStyle(fontWeight: FontWeight.w600)),
            SizedBox(height: 8),
            TextField(
              controller: budgetCtrl,
              keyboardType: TextInputType.number,
              onChanged: (v) => ctrl.budget.value =
                  double.tryParse(v) ?? 0,
              decoration: InputDecoration(
                hintText: 'e.g. 20000',
                prefixIcon: Icon(Icons.currency_rupee),
              ),
            ),
            SizedBox(height: 20),

            // Interests
            Text('Your Interests',
                style: TextStyle(fontWeight: FontWeight.w600)),
            SizedBox(height: 8),
            Obx(() => Wrap(
              spacing: 8, runSpacing: 8,
              children: interests.map((interest) {
                final selected = ctrl.selectedInterests
                    .contains(interest);
                return FilterChip(
                  label: Text(interest),
                  selected: selected,
                  onSelected: (_) => ctrl.toggleInterest(interest),
                  selectedColor: AppColors.primaryLight,
                  checkmarkColor: AppColors.primary,
                );
              }).toList(),
            )),
            SizedBox(height: 20),

            // Travel Style
            Text('Travel Style',
                style: TextStyle(fontWeight: FontWeight.w600)),
            SizedBox(height: 8),
            Obx(() => Row(
              children: styles.map((s) {
                final sel = ctrl.travelStyle.value == s;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => ctrl.travelStyle.value = s,
                    child: Container(
                      margin: EdgeInsets.only(right: 8),
                      padding: EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: sel ? AppColors.primary
                            : AppColors.surface,
                        border: Border.all(
                            color: sel ? AppColors.primary
                                : AppColors.cardBorder),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(s,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: sel ? Colors.white
                                : AppColors.textDark,
                            fontWeight: FontWeight.w500,
                          )),
                    ),
                  ),
                );
              }).toList(),
            )),
            SizedBox(height: 32),

            // Generate Button
            Obx(() => SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton.icon(
                icon: ctrl.isGenerating.value
                    ? SizedBox(
                  width: 20, height: 20,
                  child: CircularProgressIndicator(
                      color: Colors.white, strokeWidth: 2),
                )
                    : Icon(Icons.auto_awesome, color: Colors.white),
                label: Text(
                  ctrl.isGenerating.value
                      ? 'Generating...' : 'Generate Itinerary',
                  style: TextStyle(fontSize: 16),
                ),
                onPressed: ctrl.isGenerating.value
                    ? null : ctrl.generateItinerary,
              ),
            )),
            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
