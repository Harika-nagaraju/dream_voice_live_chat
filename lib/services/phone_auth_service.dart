import 'package:firebase_auth/firebase_auth.dart';

/// Service to handle phone authentication with Firebase
/// Provides methods for sending OTP and verifying OTP codes

class PhoneAuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Send OTP to the provided phone number
  /// Returns verificationId if successful, throws exception if failed
  Future<String> sendOtp({
    required String phoneNumber,
    required Function(String verificationId, int? resendToken) onCodeSent,
    required Function(FirebaseAuthException error) onVerificationFailed,
    Function(String verificationId)? onCodeAutoRetrievalTimeout,
    Function(PhoneAuthCredential)? verificationCompleted,
  }) async {
    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        verificationCompleted: (PhoneAuthCredential credential) async {
          print('Verification completed automatically');
          // For auto-completion, sign in with the credential
          await _auth.signInWithCredential(credential);
          // The AuthWrapper will handle navigation based on auth state changes
          verificationCompleted?.call(credential);
        },
        verificationFailed: (FirebaseAuthException e) {
          print(
            'Verification failed: Code: ${e.code}, Message: ${e.message ?? 'no message'}',
          );
          onVerificationFailed(e);
        },
        codeSent: (String verificationId, int? resendToken) {
          print('Code sent successfully. Verification ID: $verificationId');
          onCodeSent(verificationId, resendToken);
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          print('Auto retrieval timed out. Verification ID: $verificationId');
          onCodeAutoRetrievalTimeout?.call(verificationId);
        },
        timeout: const Duration(seconds: 60),
      );
      return ''; // This will not be reached as verifyPhoneNumber is void
    } catch (e) {
      print('Error sending OTP: ${e.toString()}');
      rethrow;
    }
  }

  /// Verify OTP code and sign in the user
  /// Returns UserCredential if successful, throws exception if failed
  Future<UserCredential> verifyOtp({
    required String verificationId,
    required String otpCode,
  }) async {
    try {
      PhoneAuthCredential credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: otpCode,
      );

      print('Attempting to sign in with credential...');
      UserCredential userCredential = await _auth.signInWithCredential(
        credential,
      );
      print('Successfully signed in user: ${userCredential.user?.uid}');

      return userCredential;
    } catch (e) {
      print('Error verifying OTP: $e');
      rethrow;
    }
  }

  /// Sign out the current user
  Future<void> signOut() async {
    try {
      await _auth.signOut();
      print('Successfully signed out');
    } catch (e) {
      print('Error signing out: $e');
      rethrow;
    }
  }

  /// Get current user
  User? getCurrentUser() {
    return _auth.currentUser;
  }

  /// Check if user is signed in
  bool isUserSignedIn() {
    return _auth.currentUser != null;
  }

  /// Add support for Firebase test phone numbers
  static const Map<String, String> testPhoneNumbers = {
    '+11234567890': '123456', // Test number with fixed OTP
    '+919440531512': '123456', // Your specific test number
    '+919999999999': '123456',
    '+918888888888': '123456',
  };

  /// Check if phone number is a test number
  static bool isTestPhoneNumber(String phoneNumber) {
    return testPhoneNumbers.containsKey(phoneNumber);
  }

  /// Get test OTP for test phone numbers
  static String? getTestOtp(String phoneNumber) {
    return testPhoneNumbers[phoneNumber];
  }
}
