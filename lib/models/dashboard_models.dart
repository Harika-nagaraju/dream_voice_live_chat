class DashboardResponse {
  final int status;
  final bool isDisplayMessage;
  final String message;
  final List<DashboardData> recordList;
  final int totalRecords;
  final String token;

  DashboardResponse({
    required this.status,
    required this.isDisplayMessage,
    required this.message,
    required this.recordList,
    required this.totalRecords,
    required this.token,
  });

  factory DashboardResponse.fromJson(Map<String, dynamic> json) {
    return DashboardResponse(
      status: json['status']?.toInt() ?? 0,
      isDisplayMessage: json['isDisplayMessage'] ?? false,
      message: json['message'] ?? '',
      recordList: json['recordList'] != null
          ? (json['recordList'] as List)
                .map((item) => DashboardData.fromJson(item))
                .toList()
          : [],
      totalRecords: json['totalRecords']?.toInt() ?? 0,
      token: json['token'] ?? '',
    );
  }
}

class DashboardData {
  final List<TopRanker> topRankers;
  final List<dynamic> trendingVideo; // Can be empty, so keeping as dynamic
  final List<TrendingAudio> trendingAudio;

  DashboardData({
    required this.topRankers,
    required this.trendingVideo,
    required this.trendingAudio,
  });

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    return DashboardData(
      topRankers: json['topRankers'] != null
          ? (json['topRankers'] as List)
                .map((item) => TopRanker.fromJson(item))
                .toList()
          : [],
      trendingVideo: json['trendingVideo'] ?? [],
      trendingAudio: json['trendingAudio'] != null
          ? (json['trendingAudio'] as List)
                .map((item) => TrendingAudio.fromJson(item))
                .toList()
          : [],
    );
  }
}

class TopRanker {
  final String id;
  final String name;
  final String profileImage;
  final int points;
  final int rank;

  TopRanker({
    required this.id,
    required this.name,
    required this.profileImage,
    required this.points,
    required this.rank,
  });

  factory TopRanker.fromJson(Map<String, dynamic> json) {
    return TopRanker(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      profileImage: json['profileImage'] ?? '',
      points: json['points']?.toInt() ?? 0,
      rank: json['rank']?.toInt() ?? 0,
    );
  }
}

class TrendingAudio {
  final String id;
  final String status;
  final bool isPublic;
  final List<String> participants;
  final List<String> activeSpeakers;
  final String category;
  final String name;
  final String hostId;
  final String type;
  final String password;
  final String language;
  final String coverImage;
  final Map<String, dynamic>? createdAt;
  final Map<String, dynamic>? updatedAt;
  final int participantCount;

  TrendingAudio({
    required this.id,
    required this.status,
    required this.isPublic,
    required this.participants,
    required this.activeSpeakers,
    required this.category,
    required this.name,
    required this.hostId,
    required this.type,
    required this.password,
    required this.language,
    required this.coverImage,
    this.createdAt,
    this.updatedAt,
    required this.participantCount,
  });

  factory TrendingAudio.fromJson(Map<String, dynamic> json) {
    return TrendingAudio(
      id: json['id'] ?? '',
      status: json['status'] ?? '',
      isPublic: json['isPublic'] ?? false,
      participants:
          (json['participants'] as List?)?.map((e) => e.toString()).toList() ??
          [],
      activeSpeakers:
          (json['activeSpeakers'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      category: json['category'] ?? '',
      name: json['name'] ?? '',
      hostId: json['hostId'] ?? '',
      type: json['type'] ?? '',
      password: json['password'] ?? '',
      language: json['language'] ?? '',
      coverImage: json['coverImage'] ?? '',
      createdAt: json['createdAt'] as Map<String, dynamic>?,
      updatedAt: json['updatedAt'] as Map<String, dynamic>?,
      participantCount: json['participantCount']?.toInt() ?? 0,
    );
  }
}
