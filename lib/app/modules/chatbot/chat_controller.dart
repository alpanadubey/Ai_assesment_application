import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../services/gemini_service.dart';

class ChatMessage {
  final String text;
  final bool isUser;
  ChatMessage({required this.text, required this.isUser});
}

class ChatController extends GetxController {
  final messages = <ChatMessage>[].obs;
  final isLoading = false.obs;
  final textController = TextEditingController();
  late final GeminiChatSession _chat;
  late final String topic;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>? ?? {};
    topic = args['topic'] as String? ?? 'technology';

    final gemini = Get.find<GeminiService>();
    _chat = gemini.startChatSession(topic);

    messages.add(ChatMessage(
      text:
          'Hi! I\'m your AI study coach for $topic. Ask me anything about the topic!',
      isUser: false,
    ));
  }

  @override
  void onClose() {
    textController.dispose();
    super.onClose();
  }

  Future<void> sendMessage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    messages.add(ChatMessage(text: trimmed, isUser: true));
    textController.clear();
    isLoading.value = true;

    try {
      final reply = await _chat.sendMessage(trimmed);
      messages.add(ChatMessage(text: reply, isUser: false));
    } catch (e) {
      messages.add(ChatMessage(
        text: 'Error: ${e.toString()}',
        isUser: false,
      ));
    } finally {
      isLoading.value = false;
    }
  }
}
