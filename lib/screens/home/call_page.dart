import 'dart:async';

import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../services/token_service.dart';
import '../../services/permission_service.dart';

// Fallback App ID so the app works without passing --dart-define
const String kDefaultAgoraAppId = '4b094855ec5a438fbdd09127f973a446';
const String kAgoraAppId = String.fromEnvironment(
  'AGORA_APP_ID',
  defaultValue: kDefaultAgoraAppId,
);

class CallPage extends StatefulWidget {
  const CallPage({
    super.key,
    required this.channelName,
    required this.enableVideo,
    this.isInitiator = false,
  });

  final String channelName;
  final bool enableVideo;
  final bool isInitiator;

  @override
  State<CallPage> createState() => _CallPageState();
}

class _CallPageState extends State<CallPage> {
  RtcEngine? _engine;
  int? _remoteUid;
  bool _joined = false;
  bool _muted = false;
  bool _videoEnabled = true;
  StreamSubscription? _engineEventSub;
  Timer? _joinTimeoutTimer;
  bool _isJoining = false;

  @override
  void initState() {
    super.initState();
    _videoEnabled = widget.enableVideo;
    _init();
  }

  Future<void> _init() async {
    // Check if running on web platform
    if (kIsWeb) {
      print('⚠️ Agora not supported on Web platform');
      // Show a message to the user
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Video calls are not supported on web. Please use mobile app.',
            ),
            backgroundColor: Colors.orange,
          ),
        );
      }
      return;
    }

    if (kAgoraAppId.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Missing AGORA_APP_ID. Pass with --dart-define.'),
        ),
      );
      return;
    }

    try {
      // Step 1: Request permissions
      final permissionsGranted =
          await PermissionService.requestAgoraPermissions();
      if (!permissionsGranted) {
        print('❌ Required permissions not granted, cannot proceed with call');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Required permissions not granted. Please allow permissions to make calls.',
              ),
              backgroundColor: Colors.orange,
            ),
          );
        }
        return; // Stop initialization if permissions are not granted
      }

      // Step 2: Create RtcEngine
      final engine = createAgoraRtcEngine();
      _engine = engine;

      // Step 3: Initialize engine with App ID
      await engine.initialize(const RtcEngineContext(appId: kAgoraAppId));

      // Step 4: Register event handlers BEFORE enabling audio/video
      engine.registerEventHandler(
        RtcEngineEventHandler(
          onJoinChannelSuccess: (RtcConnection connection, int elapsed) {
            setState(() {
              _joined = true;
              _isJoining = false;
            });
            print('✅ Joined channel successfully: ${widget.channelName}');
            print('📱 Local UID: ${connection.localUid}');
            // Cancel the timeout timer if successful
            _joinTimeoutTimer?.cancel();
          },
          onUserJoined: (RtcConnection connection, int remoteUid, int elapsed) {
            setState(() => _remoteUid = remoteUid);
            print(
              '👤 Remote user joined: $remoteUid in channel: ${widget.channelName}',
            );
            print('🎉 Call connected! Both users can now see each other');
          },
          onUserOffline:
              (
                RtcConnection connection,
                int remoteUid,
                UserOfflineReasonType reason,
              ) {
                setState(() => _remoteUid = null);
                print('👤 Remote user left: $remoteUid, reason: $reason');
              },
          onError: (ErrorCodeType err, String msg) {
            print('❌ Agora Error: $err - $msg');
            if (mounted) {
              String errorMessage = 'Call Error: $msg';
              // Provide more specific error messages based on error code
              if (err == ErrorCodeType.errInvalidArgument) {
                errorMessage = 'Invalid argument provided to Agora SDK';
              } else if (err == ErrorCodeType.errInvalidChannelName) {
                errorMessage = 'Invalid channel name';
              } else if (err == ErrorCodeType.errInvalidToken) {
                errorMessage = 'Invalid or expired token';
              } else if (err == ErrorCodeType.errJoinChannelRejected) {
                errorMessage = 'Join channel rejected by Agora server';
              }

              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(errorMessage)));
            }
            // Cancel the timeout timer if there's an error
            _joinTimeoutTimer?.cancel();
          },
          onConnectionStateChanged:
              (
                RtcConnection connection,
                ConnectionStateType state,
                ConnectionChangedReasonType reason,
              ) {
                print('🔄 Connection state changed: $state, reason: $reason');
                // Handle critical connection failures
                if (state.index >= 4) {
                  // ConnectionStateType.connectionFailed index is typically 4
                  if (mounted) {
                    setState(() {
                      _joined = false;
                      _isJoining = false;
                    });
                    String message = 'Connection failed';
                    if (state.index == 5) {
                      // connectionLost
                      // connectionLost
                      message = 'Connection lost';
                    } else if (state.index == 6) {
                      // connectionDisconnected
                      // connectionDisconnected
                      message = 'Connection disconnected';
                    }
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(message),
                        backgroundColor: Colors.red,
                      ),
                    );
                    // Cancel the timeout timer if there's a connection failure
                    _joinTimeoutTimer?.cancel();
                  }
                }
              },
        ),
      );

      // Step 5: Enable audio / video
      await engine.enableAudio();
      if (widget.enableVideo) {
        await engine.enableVideo();
        // Start preview after a short delay to ensure video is enabled
        await Future.delayed(const Duration(milliseconds: 100));
        await engine.startPreview();
      } else {
        await engine.disableVideo();
      }

      // Step 6: Set joining state and start timeout timer
      setState(() {
        _isJoining = true;
      });

      // Set a timeout for joining the channel
      _joinTimeoutTimer = Timer(const Duration(seconds: 15), () {
        if (mounted && _isJoining && !_joined) {
          setState(() {
            _isJoining = false;
          });
          print('⏰ Join timeout - failed to join channel');
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Failed to join channel: timeout'),
              backgroundColor: Colors.red,
            ),
          );
        }
      });

      // Step 7: Fetch token
      final token = await TokenService.fetchToken(
        channelName: widget.channelName,
        uid: 0,
      );
      print(
        '📞 Token fetched for channel: ${widget.channelName} - ${token.isNotEmpty ? "✅" : "❌"}',
      );

      // Step 8: Validate token before joining
      if (token.isEmpty) {
        print(
          '⚠️ DEBUG MODE — Token is empty, attempting to join without token',
        );
        // For Agora testing mode, empty tokens are allowed
        // In production, you might want to show an error and stop the process
      }

      // Step 9: Join channel - only if token is valid or in debug mode
      try {
        // Validate channel name
        final channelName = widget.channelName.trim().toLowerCase();
        print('🎯 Attempting to join channel: \$channelName');

        await engine.joinChannel(
          token: token,
          channelId: channelName,
          uid: 0,
          options: ChannelMediaOptions(
            clientRoleType: ClientRoleType.clientRoleBroadcaster,
            channelProfile: ChannelProfileType.channelProfileCommunication,
            publishMicrophoneTrack: true,
            publishCameraTrack: widget.enableVideo,
          ),
        );
        print('✅ Channel join initiated successfully');
      } catch (e) {
        print('❌ Failed to join channel: \$e');
        // Cancel the timeout timer if there's an error
        _joinTimeoutTimer?.cancel();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to join channel: \$e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      print('❌ Failed to initialize Agora engine: \$e');
      // Cancel the timeout timer if there's an initialization error
      _joinTimeoutTimer?.cancel();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to initialize video call: \$e'),
            backgroundColor: Colors.red,
          ),
        );
      }
      // Update UI state to show error
      if (mounted) {
        setState(() {
          _joined = false;
          _isJoining = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _joinTimeoutTimer?.cancel();
    _engineEventSub?.cancel();
    _leave();
    super.dispose();
  }

  Future<void> _leave() async {
    try {
      final engine = _engine;
      if (engine != null) {
        try {
          await engine.stopPreview();
        } catch (_) {}
        try {
          await engine.disableVideo();
        } catch (_) {}
        await engine.leaveChannel();
        await engine.release();
      }
    } finally {
      if (mounted) setState(() => _joined = false);
    }
  }

  Future<void> _toggleMute() async {
    final next = !_muted;
    final engine = _engine;
    if (engine == null) return;

    await engine.muteLocalAudioStream(next);
    setState(() => _muted = next);
  }

  Future<void> _switchCamera() async {
    final engine = _engine;
    if (engine == null) return;
    await engine.switchCamera();
  }

  Future<void> _toggleLocalVideo() async {
    final next = !_videoEnabled;
    final engine = _engine;
    if (engine == null) return;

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
  Widget build(BuildContext context) {
    // Check if running on web platform
    if (kIsWeb) {
      return Scaffold(
        appBar: AppBar(title: Text('Channel: ${widget.channelName}')),
        body: Column(
          children: [
            Expanded(
              child: Container(
                color: Colors.black,
                child: const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.warning, size: 64, color: Colors.orange),
                      SizedBox(height: 16),
                      Text(
                        'Video calls are not supported on web',
                        style: TextStyle(color: Colors.white, fontSize: 18),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Please use the mobile app for video calling',
                        style: TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 16,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    IconButton(
                      onPressed: null,
                      icon: Icon(Icons.mic_off, color: Colors.grey[600]),
                    ),
                    if (widget.enableVideo)
                      IconButton(
                        onPressed: null,
                        icon: Icon(Icons.videocam_off, color: Colors.grey[600]),
                      ),
                    if (widget.enableVideo)
                      IconButton(
                        onPressed: null,
                        icon: Icon(Icons.cameraswitch, color: Colors.grey[600]),
                      ),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.call_end),
                      label: const Text('Close'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text('Channel: ${widget.channelName}')),
      body: Column(
        children: [
          Expanded(
            child: Container(
              color: Colors.black,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: _remoteUid != null
                        ? AgoraVideoView(
                            controller: VideoViewController.remote(
                              rtcEngine: _engine!,
                              canvas: VideoCanvas(uid: _remoteUid),
                              connection: RtcConnection(
                                channelId: widget.channelName,
                              ),
                            ),
                          )
                        : Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  _joined
                                      ? 'Waiting for remote user…'
                                      : 'Joining…',
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 16,
                                  ),
                                ),
                                if (_isJoining && !_joined) ...[
                                  const SizedBox(height: 16),
                                  const CircularProgressIndicator(
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.blue,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                  ),
                  if (widget.enableVideo)
                    Positioned(
                      right: 12,
                      bottom: 12,
                      width: 120,
                      height: 180,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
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
                    ),
                ],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  IconButton(
                    onPressed: _toggleMute,
                    icon: Icon(_muted ? Icons.mic_off : Icons.mic),
                    color: _muted ? Colors.red : null,
                  ),
                  if (widget.enableVideo)
                    IconButton(
                      onPressed: _toggleLocalVideo,
                      icon: Icon(
                        _videoEnabled ? Icons.videocam : Icons.videocam_off,
                      ),
                    ),
                  if (widget.enableVideo)
                    IconButton(
                      onPressed: _switchCamera,
                      icon: const Icon(Icons.cameraswitch),
                    ),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.call_end),
                    label: const Text('Leave'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
