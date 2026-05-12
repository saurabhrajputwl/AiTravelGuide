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
    'Adventure',
    'Food',
    'Culture',
    'Nature',
    'Nightlife',
    'Shopping',
    'History',
    'Temples',
    'Spirituality',
    'Partying',
    'Wildlife',
    'Trekking',
    'Road Trips',
    'Photography',
    'Museums',
    'Architecture',
    'Local Markets',
    'Relaxation',
    'Camping',
    'Water Sports',
    'Honeymoon',
    'Family Fun',
    'Hidden Gems',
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

            // Replace your Generate Button section with this validated version.

            Obx(() => SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton.icon(
                icon: ctrl.isGenerating.value
                    ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
                    : const Icon(Icons.auto_awesome, color: Colors.white),
                label: Text(
                  ctrl.isGenerating.value
                      ? 'Generating...'
                      : 'Generate Itinerary',
                  style: const TextStyle(fontSize: 16),
                ),
                onPressed: ctrl.isGenerating.value
                    ? null
                    : () async {
                  // Destination validation
                  if (destCtrl.text.trim().isEmpty) {
                    Get.snackbar(
                      'Validation Error',
                      'Please enter a destination.',
                      snackPosition: SnackPosition.TOP,
                    );
                    return;
                  }

                  // Start date validation
                  if (ctrl.startDate.value == null) {
                    Get.snackbar(
                      'Validation Error',
                      'Please select a start date.',
                      snackPosition: SnackPosition.TOP,
                    );
                    return;
                  }

                  // End date validation
                  if (ctrl.endDate.value == null) {
                    Get.snackbar(
                      'Validation Error',
                      'Please select an end date.',
                      snackPosition: SnackPosition.TOP,
                    );
                    return;
                  }

                  // Date order validation
                  if (ctrl.endDate.value!
                      .isBefore(ctrl.startDate.value!)) {
                    Get.snackbar(
                      'Validation Error',
                      'End date cannot be before start date.',
                      snackPosition: SnackPosition.TOP,
                    );
                    return;
                  }

                  // Budget validation
                  final budget =
                  double.tryParse(budgetCtrl.text.trim());

                  if (budget == null || budget <= 0) {
                    Get.snackbar(
                      'Validation Error',
                      'Please enter a valid budget greater than 0.',
                      snackPosition: SnackPosition.TOP,
                    );
                    return;
                  }

                  // Interests validation
                  if (ctrl.selectedInterests.isEmpty) {
                    Get.snackbar(
                      'Validation Error',
                      'Please select at least one interest.',
                      snackPosition: SnackPosition.TOP,
                    );
                    return;
                  }

                  // Travel style validation
                  if (ctrl.travelStyle.value.isEmpty) {
                    Get.snackbar(
                      'Validation Error',
                      'Please select a travel style.',
                      snackPosition: SnackPosition.TOP,
                    );
                    return;
                  }

                  // Save validated values
                  ctrl.destination.value =
                      destCtrl.text.trim();
                  ctrl.budget.value = budget;

                  // Generate itinerary
                  await ctrl.generateItinerary();
                },
              ),
            )),

            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
