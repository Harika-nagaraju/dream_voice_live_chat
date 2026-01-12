import 'package:permission_handler/permission_handler.dart';

class PermissionService {
  /// Request necessary permissions for Agora calls
  static Future<bool> requestAgoraPermissions() async {
    // List of permissions needed for Agora calls
    List<Permission> permissions = [Permission.microphone];

    // Add camera permission if video is enabled
    if (await Permission.camera.isDenied) {
      permissions.add(Permission.camera);
    }

    // Request permissions
    Map<Permission, PermissionStatus> statuses = await permissions.request();

    // Check if all permissions are granted
    bool allGranted = statuses.values.every((status) => status.isGranted);

    if (!allGranted) {
      // Some permissions were denied
      print('⚠️ Some permissions were denied: \$statuses');

      // Show which permissions are denied
      statuses.forEach((permission, status) {
        if (!status.isGranted) {
          print('❌ Permission denied: \$permission');
        }
      });
    } else {
      print('✅ All required permissions granted');
    }

    return allGranted;
  }

  /// Check if permissions are already granted
  static Future<bool> checkAgoraPermissions() async {
    final micStatus = await Permission.microphone.status;
    final cameraStatus = await Permission.camera.status;

    bool micGranted = micStatus.isGranted;
    bool cameraGranted = cameraStatus.isGranted;

    print('🎤 Microphone permission: \${micGranted ? "GRANTED" : "DENIED"}');
    print('📷 Camera permission: \${cameraGranted ? "GRANTED" : "DENIED"}');

    return micGranted && cameraGranted;
  }

  /// Open app settings to allow user to grant permissions
  static Future<void> openSettings() async {
    await openAppSettings();
  }
}
