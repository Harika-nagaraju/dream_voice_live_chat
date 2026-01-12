import 'package:flutter/foundation.dart';
import 'package:dream_voice_live_chat/models/room_model.dart';
import 'package:dream_voice_live_chat/models/chat_message_model.dart';
import 'package:dream_voice_live_chat/models/user_model.dart';
import 'package:dream_voice_live_chat/models/gift_model.dart';

class AudioRoomProvider extends ChangeNotifier {
  final String roomId;

  bool _isLoading = false;
  String? _error;
  RoomModel? _room;
  List<ChatMessage> _messages = [];
  bool _isMuted = false;
  bool _isHandRaised = false;
  bool _isLiked = false;
  int _likeCount = 0;

  AudioRoomProvider({required this.roomId});

  bool get isLoading => _isLoading;
  String? get error => _error;
  RoomModel? get room => _room;
  List<ChatMessage> get messages => List.unmodifiable(_messages);
  bool get isMuted => _isMuted;
  bool get isHandRaised => _isHandRaised;
  bool get isLiked => _isLiked;
  int get likeCount => _likeCount;

  Future<void> initialize() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Simulate fetching room data
      await Future.delayed(const Duration(seconds: 1));

      // Create mock room data
      _room = RoomModel(
        id: roomId,
        name: 'Sample Room',
        category: 'Music',
        host: UserModel(
          id: 'host_1',
          displayName: 'DJ Sarah',
          avatarUrl: 'https://i.pravatar.cc/150?img=5',
          isOnline: true,
        ),
        speakers: [
          UserModel(
            id: 'speaker_1',
            displayName: 'Alex Johnson',
            avatarUrl: 'https://i.pravatar.cc/150?img=1',
            isOnline: true,
          ),
          UserModel(
            id: 'speaker_2',
            displayName: 'Maria Garcia',
            avatarUrl: 'https://i.pravatar.cc/150?img=2',
            isOnline: true,
          ),
        ],
        listenerCount: 1250,
      );

      // Create mock messages
      _messages = [
        ChatMessage(
          sender: UserModel(
            id: 'user_1',
            displayName: 'John Doe',
            avatarUrl: 'https://i.pravatar.cc/150?img=3',
            isOnline: true,
          ),
          text: 'Great music!',
          timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
        ),
        ChatMessage(
          sender: UserModel(
            id: 'user_2',
            displayName: 'Jane Smith',
            avatarUrl: 'https://i.pravatar.cc/150?img=4',
            isOnline: true,
          ),
          text: 'Love this vibe',
          timestamp: DateTime.now().subtract(const Duration(minutes: 3)),
        ),
      ];

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _error = e.toString();
      notifyListeners();
    }
  }

  void toggleMute() {
    _isMuted = !_isMuted;
    notifyListeners();
  }

  void toggleHandRaise() {
    _isHandRaised = !_isHandRaised;
    notifyListeners();
  }

  void toggleLike() {
    if (!_isLiked) {
      _likeCount++;
    } else {
      _likeCount--;
    }
    _isLiked = !_isLiked;
    notifyListeners();
  }

  void sendGift(Gift gift) {
    // TODO: Implement actual gift sending logic
    // For now, just notify listeners
    notifyListeners();
  }

  void sendMessage(String text) {
    final message = ChatMessage(
      sender: UserModel(
        id: 'current_user',
        displayName: 'You',
        avatarUrl: 'https://i.pravatar.cc/150?img=6',
        isOnline: true,
      ),
      text: text,
      timestamp: DateTime.now(),
    );

    _messages.insert(0, message);
    notifyListeners();
  }
}
