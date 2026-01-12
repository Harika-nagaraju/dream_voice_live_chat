import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';

class FacebookAuthService {
  static Future<UserCredential?> signInWithFacebook() async {
    try {
      // Check if Facebook SDK is properly initialized
      // Some platforms may need initialization

      // Trigger the sign-in process
      final LoginResult result = await FacebookAuth.instance
          .login(); // by default requests email and name

      // Check if login was cancelled or failed
      if (result.status == LoginStatus.success) {
        // Get the access token
        final OAuthCredential facebookAuthCredential =
            FacebookAuthProvider.credential(result.accessToken!.token);

        // Sign in to Firebase with the Facebook credential
        return await FirebaseAuth.instance.signInWithCredential(
          facebookAuthCredential,
        );
      } else {
        // Login was cancelled or failed
        print('Facebook login status: ${result.status}');
        print('Facebook login message: ${result.message}');
        return null;
      }
    } catch (e) {
      print('Facebook sign-in error: $e');
      // Specifically handle Facebook SDK not initialized error
      if (e.toString().toLowerCase().contains('not initialized')) {
        print(
          'Facebook SDK not initialized. This may be platform-specific issue.',
        );
      }
      return null;
    }
  }
}
