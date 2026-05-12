import 'package:ai_travelguide/services/gemini_services.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
// import '../services/gemini_service.dart';
import '../controllers/trip_controller.dart';
import '../core/constants/app_colors.dart';

class ChatScreen extends StatelessWidget {
  final _gemini = GeminiService();
  final _trip   = Get.find<TripController>();
  final _msgCtrl = TextEditingController();
  final messages = <Map<String, String>>[].obs;
  final isLoading = false.obs;

  @override
  Widget build(BuildContext context) {
    // Add welcome message
    if (messages.isEmpty) {
      messages.add({'role': 'ai',
        'text': 'Hi! I\'m TravelMate AI. Ask me anything about'
            ' your trip to ${_trip.destination.value}!'});
    }
    return Scaffold(
      appBar: AppBar(title: Text('AI Travel Assistant')),
      body: Column(
        children: [
          Expanded(
            child: Obx(() => ListView.builder(
              padding: EdgeInsets.all(16),
              itemCount: messages.length,
              itemBuilder: (ctx, i) {
                final msg = messages[i];
                final isAI = msg['role'] == 'ai';
                return Align(
                  alignment: isAI ? Alignment.centerLeft
                      : Alignment.centerRight,
                  child: Container(
                    margin: EdgeInsets.only(bottom: 10),
                    padding: EdgeInsets.all(12),
                    constraints: BoxConstraints(maxWidth:
                    MediaQuery.of(ctx).size.width * 0.75),
                    decoration: BoxDecoration(
                      color: isAI ? AppColors.primaryLight
                          : AppColors.primary,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(16),
                        topRight: Radius.circular(16),
                        bottomLeft: Radius.circular(isAI ? 4 : 16),
                        bottomRight: Radius.circular(isAI ? 16 : 4),
                      ),
                    ),
                    child: Text(msg['text'] ?? '',
                        style: TextStyle(
                          color: isAI ? AppColors.primaryDark
                              : Colors.white,
                          fontSize: 14,
                        )),
                  ),
                );
              },
            )),
          ),
          // Input bar
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(
                  color: AppColors.cardBorder)),
            ),
            child: Row(children: [
              Expanded(
                child: TextField(
                  controller: _msgCtrl,
                  decoration: InputDecoration(
                    hintText: 'Ask about your trip...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    contentPadding: EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                  ),
                ),
              ),
              SizedBox(width: 8),
              Obx(() => CircleAvatar(
                backgroundColor: AppColors.primary,
                child: isLoading.value
                    ? SizedBox(
                  width: 20, height: 20,
                  child: CircularProgressIndicator(
                      color: Colors.white, strokeWidth: 2),
                )
                    : IconButton(
                  icon: Icon(Icons.send, color: Colors.white,
                      size: 20),
                  onPressed: _sendMessage,
                ),
              )),
            ]),
          ),
        ],
      ),
    );
  }

  Future<void> _sendMessage() async {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty) return;
    messages.add({'role': 'user', 'text': text});
    _msgCtrl.clear();
    isLoading.value = true;
    final context = 'Destination: ${_trip.destination.value}, '
        'Budget: Rs.${_trip.budget.value}';
    final reply = await _gemini.chat(text, context);
    messages.add({'role': 'ai', 'text': reply});
    isLoading.value = false;
  }
}
