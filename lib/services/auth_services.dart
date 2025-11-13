import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Get current signed-in user
  User? get currentUser => _auth.currentUser;

  /// Register with email and password
  Future<User?> registerWithEmail(String email, String password) async {
    try {
      final result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return result.user;
    } on FirebaseAuthException catch (e) {
      print('Email Registration Error: ${e.message}');
      return null;
    } catch (e) {
      print('Unknown Registration Error: $e');
      return null;
    }
  }

  /// Sign in with email and password
  Future<User?> signInWithEmail(String email, String password) async {
    try {
      final result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return result.user;
    } on FirebaseAuthException catch (e) {
      print('Email SignIn Error: ${e.message}');
      return null;
    } catch (e) {
      print('Unknown SignIn Error: $e');
      return null;
    }
  }

  /// Start phone sign-in process
  Future<void> signInWithPhone(
      String phoneNumber,
      Function(String verificationId) codeSent,
      ) async {
    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        timeout: const Duration(seconds: 60),
        verificationCompleted: (PhoneAuthCredential credential) async {
          final result = await _auth.signInWithCredential(credential);
          print('Auto sign-in with phone successful: ${result.user?.phoneNumber}');
        },
        verificationFailed: (FirebaseAuthException e) {
          print('Phone verification failed: ${e.message}');
        },
        codeSent: (String verificationId, int? resendToken) {
          print('Verification code sent to $phoneNumber');
          codeSent(verificationId);
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          print('Auto-retrieval timed out');
        },
      );
    } catch (e) {
      print('Phone SignIn Error: $e');
    }
  }

  /// Verify SMS code and sign in
  Future<User?> verifySmsCode(String verificationId, String smsCode) async {
    try {
      PhoneAuthCredential credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: smsCode,
      );
      final result = await _auth.signInWithCredential(credential);
      return result.user;
    } on FirebaseAuthException catch (e) {
      print('SMS Verification Error: ${e.message}');
      return null;
    } catch (e) {
      print('Unknown SMS Verification Error: $e');
      return null;
    }
  }

  /// Sign out the current user
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      print('SignOut Error: $e');
    }
  }
}
