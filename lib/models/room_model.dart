import 'package:dream_voice_live_chat/models/user_model.dart';

class CreateRoomRequest {
  final String name;
  final String type;
  final String category;
  final bool isPublic;
  final String language;
  final int maxParticipants;
  final String password;
  CreateRoomRequest({
    required this.name,
    required this.type,
    required this.category,
    required this.isPublic,
    required this.language,
    required this.maxParticipants,
    required this.password,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'type': type,
      'category': category,
      'isPublic': isPublic,
      'language': language,
      'maxParticipants': maxParticipants,
      'password': password,
    };
  }
}

class CreateRoomResponse {
  final int status;
  final bool isDisplayMessage;
  final String message;
  final List<RoomData> recordList;
  final int totalRecords;
  final String token;

  CreateRoomResponse({
    required this.status,
    required this.isDisplayMessage,
    required this.message,
    required this.recordList,
    required this.totalRecords,
    required this.token,
  });

  factory CreateRoomResponse.fromJson(Map<String, dynamic> json) {
    return CreateRoomResponse(
      status: json['status']?.toInt() ?? 0,
      isDisplayMessage: json['isDisplayMessage'] ?? false,
      message: json['message'] ?? '',
      recordList: json['recordList'] != null
          ? (json['recordList'] as List)
                .map((item) => RoomData.fromJson(item))
                .toList()
          : [],
      totalRecords: json['totalRecords']?.toInt() ?? 0,
      token: json['token'] ?? '',
    );
  }
}

class RoomData {
  final String id;
  final String hostId;
  final String name;
  final String category;
  final String language;
  final bool isPublic;
  final String password;
  final String type;
  final String coverImage;
  final String status;
  final dynamic createdAt;
  final dynamic updatedAt;
  final List<String> activeSpeakers;
  final List<String> participants;
  final int participantCount;
  final int maxParticipants;
  final String rtcToken;
  final String rtmToken;

  RoomData({
    required this.id,
    required this.hostId,
    required this.name,
    required this.category,
    required this.language,
    required this.isPublic,
    required this.password,
    required this.type,
    required this.coverImage,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    required this.activeSpeakers,
    required this.participants,
    required this.participantCount,
    required this.maxParticipants,
    required this.rtcToken,
    required this.rtmToken,
  });

  factory RoomData.fromJson(Map<String, dynamic> json) {
    return RoomData(
      id: json['id'] ?? '',
      hostId: json['hostId'] ?? '',
      name: json['name'] ?? '',
      category: json['category'] ?? '',
      language: json['language'] ?? '',
      isPublic: json['isPublic'] ?? false,
      password: json['password'] ?? '',
      type: json['type'] ?? '',
      coverImage: json['coverImage'] ?? '',
      status: json['status'] ?? '',
      createdAt: _parseTimestamp(json['createdAt']) ?? '',
      updatedAt: _parseTimestamp(json['updatedAt']) ?? '',
      activeSpeakers:
          (json['activeSpeakers'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      participants:
          (json['participants'] as List?)?.map((e) => e.toString()).toList() ??
          [],
      participantCount: json['participantCount']?.toInt() ?? 0,
      maxParticipants: json['maxParticipants']?.toInt() ?? 0,
      rtcToken: json['token'] ?? '', // RTC token is in the 'token' field
      rtmToken: json['rtmToken'] ?? '', // RTM token is in the 'rtmToken' field
    );
  }

  static String _parseTimestamp(dynamic timestamp) {
    if (timestamp == null) return '';

    // If it's already a string, return it as is
    if (timestamp is String) return timestamp;

    // If it's a map (Firestore timestamp format), extract the date
    if (timestamp is Map<String, dynamic>) {
      final seconds = timestamp['_seconds'];
      if (seconds != null) {
        try {
          final dateTime = DateTime.fromMillisecondsSinceEpoch(seconds * 1000);
          return dateTime.toString();
        } catch (e) {
          return '';
        }
      }
    }

    return timestamp.toString();
  }
}

class RoomModel {
  final String id;
  final String name;
  final String category;
  final UserModel? host;
  final List<UserModel> speakers;
  final int listenerCount;

  RoomModel({
    required this.id,
    required this.name,
    required this.category,
    this.host,
    required this.speakers,
    required this.listenerCount,
  });
}

// Model for join room response
class JoinRoomResponse {
  final int status;
  final bool isDisplayMessage;
  final String message;
  final List<JoinRoomData> recordList;
  final int totalRecords;
  final String token;

  JoinRoomResponse({
    required this.status,
    required this.isDisplayMessage,
    required this.message,
    required this.recordList,
    required this.totalRecords,
    required this.token,
  });

  factory JoinRoomResponse.fromJson(Map<String, dynamic> json) {
    return JoinRoomResponse(
      status: json['status']?.toInt() ?? 0,
      isDisplayMessage: json['isDisplayMessage'] ?? false,
      message: json['message'] ?? '',
      recordList: json['recordList'] != null
          ? (json['recordList'] as List)
                .map((item) => JoinRoomData.fromJson(item))
                .toList()
          : [],
      totalRecords: json['totalRecords']?.toInt() ?? 0,
      token: json['token'] ?? '',
    );
  }
}

class JoinRoomData {
  final RoomData room;
  final String token;
  final String rtmToken;

  JoinRoomData({
    required this.room,
    required this.token,
    required this.rtmToken,
  });

  factory JoinRoomData.fromJson(Map<String, dynamic> json) {
    return JoinRoomData(
      room: RoomData.fromJson(json['room']),
      token: json['token'] ?? '',
      rtmToken: json['rtmToken'] ?? '',
    );
  }
}
