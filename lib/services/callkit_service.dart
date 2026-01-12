import 'dart:math';

class CallkitService {
  static Future<String> showIncomingCall({
    required String callerName,
    required String channelName,
    bool isVideo = true,
  }) async {
    // In a real implementation, this would show a system-level call notification
    // For now, we'll just print to console
    print(
      '📞 Incoming call from \$callerName on channel \$channelName (Video: \$isVideo)',
    );
    final uuid = _randomUuid();
    // In a real app, this would trigger a system notification
    return uuid;
  }

  static Future<void> endCall(String uuid) async {
    // In a real implementation, this would end the system-level call notification
    print('📞 Ending call with ID: \$uuid');
  }

  static Future<void> showOutgoingCall({
    required String callId,
    required String targetName,
    required String channelName,
    bool isVideo = true,
  }) async {
    // In a real implementation, this would show an outgoing call notification
    print(
      '📞 Outgoing call to \$targetName on channel \$channelName (Video: \$isVideo)',
    );
  }

  static String _randomUuid() {
    final rand = Random();
    return List.generate(32, (_) => rand.nextInt(16).toRadixString(16)).join();
  }
}
