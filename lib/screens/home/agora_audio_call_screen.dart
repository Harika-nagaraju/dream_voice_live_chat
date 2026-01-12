import 'dart:async';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

// Minimal Agora App ID
const String kAgoraAppId = '4b094855ec5a438fbdd09127f973a446';

class AgoraAudioCallScreen extends StatefulWidget {
  final String roomId;
  final String rtcToken;
  final bool isHost;

  const AgoraAudioCallScreen({
    super.key,
    required this.roomId,
    required this.rtcToken,
    this.isHost = false,
  });

  @override
  State<AgoraAudioCallScreen> createState() => _AgoraAudioCallScreenState();
}

class _AgoraAudioCallScreenState extends State<AgoraAudioCallScreen> {
  RtcEngine? _engine;
  bool _joined = false;
  bool _muted = false;
  bool _isJoining = false;

  @override
  void initState() {
    super.initState();
    _initAgora();
  }

  Future<void> _initAgora() async {
    if (kIsWeb || kAgoraAppId.isEmpty) return;

    try {
      // Create and initialize engine
      _engine = createAgoraRtcEngine();
      await _engine!.initialize(const RtcEngineContext(appId: kAgoraAppId));

      // Register event handlers
      _engine!.registerEventHandler(
        RtcEngineEventHandler(
          onJoinChannelSuccess: (RtcConnection connection, int elapsed) {
            setState(() {
              _joined = true;
              _isJoining = false;
            });
          },
          onError: (ErrorCodeType err, String msg) {
            print('Agora Audio Error: $err - $msg');
          },
        ),
      );

      // Enable audio only
      await _engine!.enableAudio();

      // Join channel
      setState(() => _isJoining = true);
      await _engine!.joinChannel(
        token: widget.rtcToken,
        channelId: widget.roomId,
        uid: 0,
        options: ChannelMediaOptions(
          clientRoleType: widget.isHost
              ? ClientRoleType.clientRoleBroadcaster
              : ClientRoleType.clientRoleAudience,
          channelProfile: ChannelProfileType.channelProfileCommunication,
          publishMicrophoneTrack: true,
          publishCameraTrack: false, // Audio only
        ),
      );
    } catch (e) {
      print('Agora audio init error: $e');
      if (mounted) setState(() => _isJoining = false);
    }
  }

  Future<void> _leaveCall() async {
    try {
      if (_engine != null) {
        await _engine!.leaveChannel();
        await _engine!.release();
      }
    } finally {
      if (mounted) Navigator.pop(context);
    }
  }

  Future<void> _toggleMute() async {
    final engine = _engine;
    if (engine == null) return;

    final next = !_muted;
    await engine.muteLocalAudioStream(next);
    setState(() => _muted = next);
  }

  @override
  void dispose() {
    _leaveCall();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text('Room: ${widget.roomId}'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: _leaveCall,
        ),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.mic,
              size: 80,
              color: _joined ? Colors.green : Colors.grey,
            ),
            const SizedBox(height: 16),
            Text(
              _joined ? 'Connected to Audio Room' : 'Connecting...',
              style: const TextStyle(color: Colors.white, fontSize: 18),
            ),
            if (_isJoining && !_joined) ...[
              const SizedBox(height: 16),
              const CircularProgressIndicator(),
            ],
          ],
        ),
      ),
      // Bottom controls
      floatingActionButton: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Mute button
          FloatingActionButton(
            onPressed: _toggleMute,
            backgroundColor: _muted ? Colors.red : Colors.grey[800],
            child: Icon(_muted ? Icons.mic_off : Icons.mic),
          ),

          // Leave call button
          FloatingActionButton(
            onPressed: _leaveCall,
            backgroundColor: Colors.red,
            child: const Icon(Icons.call_end),
          ),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}
