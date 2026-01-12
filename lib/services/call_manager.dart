import 'dart:async';
import 'dart:math';

import '../models/call_state.dart';
import '../models/user.dart';
import 'callkit_service.dart';

class CallManager {
  static final CallManager _instance = CallManager._internal();
  factory CallManager() => _instance;
  CallManager._internal();

  final StreamController<CallInfo?> _callStateController =
      StreamController<CallInfo?>.broadcast();
  CallInfo? _currentCall;

  Stream<CallInfo?> get callStateStream => _callStateController.stream;
  CallInfo? get currentCall => _currentCall;

  // Simulate current user
  static const String currentUserId = 'current_user';
  static const String currentUserName = 'You';

  Future<String> initiateCall(User targetUser, CallType type) async {
    final callId = _generateCallId();
    final channelName = 'call_${callId}';

    _currentCall = CallInfo(
      id: callId,
      channelName: channelName,
      callerName: currentUserName,
      callerId: currentUserId,
      receiverId: targetUser.id,
      type: type,
      state: CallState.outgoing,
      timestamp: DateTime.now(),
    );

    _callStateController.add(_currentCall);

    // Show outgoing call UI
    await CallkitService.showOutgoingCall(
      callId: callId,
      targetName: targetUser.name,
      channelName: channelName,
      isVideo: type == CallType.video,
    );

    // Simulate call ringing (in real app, this would be a push notification to target user)
    _simulateIncomingCallToTarget(targetUser, callId, channelName, type);

    return callId;
  }

  Future<void> receiveIncomingCall(CallInfo callInfo) async {
    _currentCall = callInfo.copyWith(state: CallState.incoming);
    _callStateController.add(_currentCall);

    // Show incoming call UI
    await CallkitService.showIncomingCall(
      callerName: callInfo.callerName,
      channelName: callInfo.channelName,
      isVideo: callInfo.type == CallType.video,
    );
  }

  Future<void> acceptCall() async {
    if (_currentCall == null) return;

    _currentCall = _currentCall!.copyWith(state: CallState.connected);
    _callStateController.add(_currentCall);

    // End CallKit UI
    await CallkitService.endCall(_currentCall!.id);
  }

  Future<void> rejectCall() async {
    if (_currentCall == null) return;

    _currentCall = _currentCall!.copyWith(state: CallState.ended);
    _callStateController.add(_currentCall);

    // End CallKit UI
    await CallkitService.endCall(_currentCall!.id);

    _clearCurrentCall();
  }

  Future<void> endCall() async {
    if (_currentCall == null) return;

    _currentCall = _currentCall!.copyWith(state: CallState.ended);
    _callStateController.add(_currentCall);

    // End CallKit UI
    await CallkitService.endCall(_currentCall!.id);

    _clearCurrentCall();
  }

  void _clearCurrentCall() {
    _currentCall = null;
    _callStateController.add(null);
  }

  void _simulateIncomingCallToTarget(
    User targetUser,
    String callId,
    String channelName,
    CallType type,
  ) {
    // In a real app, this would send a push notification to the target user
    // For demo purposes, we'll simulate it after a delay
    Timer(const Duration(seconds: 2), () {
      if (_currentCall?.id == callId &&
          _currentCall?.state == CallState.outgoing) {
        // Simulate the target user receiving the call
        // In production, this would trigger CallKit/push notification on target device
        print('📞 Simulating incoming call to ${targetUser.name}');
      }
    });
  }

  String _generateCallId() {
    return 'call_${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(1000)}';
  }

  void dispose() {
    _callStateController.close();
  }
}
