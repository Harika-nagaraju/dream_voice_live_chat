import 'dart:async';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

// Minimal Agora App ID
const String kAgoraAppId = '4b094855ec5a438fbdd09127f973a446';

class AgoraCallScreen extends StatefulWidget {
  final String roomId;
  final String rtcToken;
  final bool isVideoCall;
  final bool isHost;

  const AgoraCallScreen({
    super.key,
    required this.roomId,
    required this.rtcToken,
    this.isVideoCall = false,
    this.isHost = false,
  });

  @override
  State<AgoraCallScreen> createState() => _AgoraCallScreenState();
}

class _AgoraCallScreenState extends State<AgoraCallScreen> {
  RtcEngine? _engine;
  int? _remoteUid;
  bool _joined = false;
  bool _muted = false;
  bool _videoEnabled = false;
  bool _isJoining = false;

  @override
  void initState() {
    super.initState();
    _videoEnabled = widget.isVideoCall;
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
          onUserJoined: (RtcConnection connection, int remoteUid, int elapsed) {
            setState(() => _remoteUid = remoteUid);
          },
          onUserOffline:
              (
                RtcConnection connection,
                int remoteUid,
                UserOfflineReasonType reason,
              ) {
                setState(() => _remoteUid = null);
              },
          onError: (ErrorCodeType err, String msg) {
            print('Agora Error: $err - $msg');
          },
        ),
      );

      // Enable audio/video
      await _engine!.enableAudio();
      if (widget.isVideoCall) {
        await _engine!.enableVideo();
        await Future.delayed(const Duration(milliseconds: 100));
        await _engine!.startPreview();
      }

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
          publishCameraTrack: widget.isVideoCall,
        ),
      );
    } catch (e) {
      print('Agora init error: $e');
      if (mounted) setState(() => _isJoining = false);
    }
  }

  Future<void> _leaveCall() async {
    try {
      if (_engine != null) {
        if (widget.isVideoCall) {
          await _engine!.stopPreview();
          await _engine!.disableVideo();
        }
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

  Future<void> _toggleVideo() async {
    final engine = _engine;
    if (engine == null) return;

    final next = !_videoEnabled;
    if (next) {
      await engine.enableVideo();
      await engine.muteLocalVideoStream(false);
      await Future.delayed(const Duration(milliseconds: 100));
      await engine.startPreview();
    } else {
      await engine.muteLocalVideoStream(true);
      await engine.stopPreview();
    }
    setState(() => _videoEnabled = next);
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
      body: Stack(
        children: [
          // Remote video view
          if (_joined && _remoteUid != null && widget.isVideoCall)
            Positioned.fill(
              child: AgoraVideoView(
                controller: VideoViewController.remote(
                  rtcEngine: _engine!,
                  canvas: VideoCanvas(uid: _remoteUid),
                  connection: RtcConnection(channelId: widget.roomId),
                ),
              ),
            ),

          // Local video preview (for host)
          if (widget.isVideoCall && widget.isHost)
            Positioned(
              right: 16,
              top: 80,
              width: 120,
              height: 160,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: _engine == null
                    ? const SizedBox.shrink()
                    : AgoraVideoView(
                        controller: VideoViewController(
                          rtcEngine: _engine!,
                          canvas: const VideoCanvas(uid: 0),
                        ),
                      ),
              ),
            ),

          // Joining indicator
          if (!_joined && _isJoining)
            const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text(
                    'Joining call...',
                    style: TextStyle(color: Colors.white),
                  ),
                ],
              ),
            ),

          // Waiting for remote user
          if (_joined && _remoteUid == null && widget.isVideoCall)
            const Center(
              child: Text(
                'Waiting for others to join...',
                style: TextStyle(color: Colors.white),
              ),
            ),
        ],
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

          // Video toggle (only for video calls)
          if (widget.isVideoCall)
            FloatingActionButton(
              onPressed: _toggleVideo,
              backgroundColor: _videoEnabled ? Colors.grey[800] : Colors.red,
              child: Icon(_videoEnabled ? Icons.videocam : Icons.videocam_off),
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
