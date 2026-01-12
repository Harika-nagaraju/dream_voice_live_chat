import 'dart:async';
import 'package:flutter/material.dart';
import '../../models/user.dart';
import '../../models/call_state.dart';
import '../../services/call_manager.dart';
import '../../services/token_service.dart';
import 'call_page.dart';

class UserListScreen extends StatefulWidget {
  const UserListScreen({super.key});

  @override
  State<UserListScreen> createState() => _UserListScreenState();
}

class _UserListScreenState extends State<UserListScreen> {
  final List<User> _users = [
    const User(id: '1', name: 'Alice Johnson', isOnline: true),
    const User(id: '2', name: 'Bob Smith', isOnline: true),
    const User(id: '3', name: 'Charlie Brown', isOnline: false),
    const User(id: '4', name: 'Diana Prince', isOnline: true),
    const User(id: '5', name: 'Eve Wilson', isOnline: false),
  ];

  final CallManager _callManager = CallManager();
  StreamSubscription<CallInfo?>? _callSubscription;

  @override
  void initState() {
    super.initState();
    _callSubscription = _callManager.callStateStream.listen((callInfo) {
      if (callInfo != null && callInfo.state == CallState.connected) {
        _navigateToCall(callInfo);
      }
    });
  }

  @override
  void dispose() {
    _callSubscription?.cancel();
    super.dispose();
  }

  Future<void> _initiateCall(User user, CallType type) async {
    if (!user.isOnline) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('${user.name} is offline')));
      return;
    }

    try {
      final callId = await _callManager.initiateCall(user, type);
      final channelName = 'call_$callId';

      print('📞 Initiating call to ${user.name} (${user.id})');
      print(
        '📞 Channel: $channelName, Type: ${type == CallType.video ? "Video" : "Audio"}',
      );

      // Send invite to the target device (for demo, we use user.id as deviceId)
      await TokenService.sendInvite(
        toDeviceId: user.id,
        channelName: channelName,
        isVideo: type == CallType.video,
        callerName: 'You',
      );

      print('📞 Outgoing call initiated: $callId');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Calling ${user.name}...')));
    } catch (e) {
      print('❌ Call initiation failed: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to initiate call: $e')));
    }
  }

  void _navigateToCall(CallInfo callInfo) {
    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CallPage(
          channelName: callInfo.channelName,
          enableVideo: callInfo.type == CallType.video,
          isInitiator: callInfo.callerId == CallManager.currentUserId,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Contacts'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _users.length,
        itemBuilder: (context, index) {
          final user = _users[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: CircleAvatar(child: Text(user.name.substring(0, 1))),
              title: Text(user.name),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.circle,
                    color: user.isOnline ? Colors.green : Colors.grey,
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  if (user.isOnline) ...[
                    IconButton(
                      icon: const Icon(Icons.call),
                      onPressed: () => _initiateCall(user, CallType.audio),
                    ),
                    IconButton(
                      icon: const Icon(Icons.videocam),
                      onPressed: () => _initiateCall(user, CallType.video),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
