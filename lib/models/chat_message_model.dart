// lib/models/chat_message_model.dart
import 'package:flutter/foundation.dart';
import 'package:dream_voice_live_chat/models/user_model.dart';

@immutable
class ChatMessage {
  final UserModel sender;
  final String text;
  final DateTime timestamp;

  const ChatMessage({
    required this.sender,
    required this.text,
    required this.timestamp,
  });

  ChatMessage copyWith({UserModel? sender, String? text, DateTime? timestamp}) {
    return ChatMessage(
      sender: sender ?? this.sender,
      text: text ?? this.text,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ChatMessage &&
        other.sender == sender &&
        other.text == text &&
        other.timestamp == timestamp;
  }

  @override
  int get hashCode => sender.hashCode ^ text.hashCode ^ timestamp.hashCode;

  @override
  String toString() {
    return 'ChatMessage(sender: $sender, text: $text, timestamp: $timestamp)';
  }
}
