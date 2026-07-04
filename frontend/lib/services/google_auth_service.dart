import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class GoogleAuthService {
  static bool _initialized = false;

  static Future<void> _initIfNeeded() async {
    if (!_initialized) {
      // Initialize the singleton instance
      // Note: For Android to return an ID token, you MUST provide the Web Client ID
      await GoogleSignIn.instance.initialize(
        serverClientId: "458589851062-a7c2aiieo96o4elkqkkfqk4ndf6r71sf.apps.googleusercontent.com",
      );
      _initialized = true;
    }
  }

  /// Initiates the Google Sign-In flow
  /// Returns "success", "cancelled", or an error message string
  static Future<String> signInWithGoogle() async {
    try {
      await _initIfNeeded();

      // Disconnect first to ensure account picker shows up (useful for testing)
      if (GoogleSignIn.instance.supportsAuthenticate()) {
         try {
           await GoogleSignIn.instance.signOut();
         } catch (_) {}
      }

      // Open the Google account picker
      final GoogleSignInAccount? account = await GoogleSignIn.instance.authenticate(
        scopeHint: [
          'email',
          'profile',
        ],
      );

      debugPrint('GoogleSignInAccount null? ${account == null}');
      if (account == null) {
        return "cancelled";
      }

      // Get authentication tokens
      final GoogleSignInAuthentication googleAuth = account.authentication;
      debugPrint('googleAuth.idToken null? ${googleAuth.idToken == null}');

      if (googleAuth.idToken != null) {
        // Successfully obtained the ID token
        debugPrint('--- Google Sign-In Success ---');
        debugPrint('User Email: ${account.email}');
        debugPrint('ID Token: ${googleAuth.idToken}');
        debugPrint('------------------------------');
        return googleAuth.idToken!;
      } else {
        debugPrint('Error: Google ID token is null.');
        return "Error: Google ID token is null.";
      }
    } on PlatformException catch (e, stack) {
      debugPrint('PlatformException caught!');
      debugPrint('Code: ${e.code}');
      debugPrint('Message: ${e.message}');
      debugPrint('Details: ${e.details}');
      debugPrint('Stacktrace: $stack');
      return "PlatformException: ${e.message}";
    } on GoogleSignInException catch (e, stack) {
      debugPrint('GoogleSignInException caught!');
      debugPrint('Code: ${e.code}');
      debugPrint('Message: ${e.description ?? e.toString()}');
      debugPrint('Stacktrace: $stack');
      if (e.code == 'sign_in_canceled' || e.code == 'sign_in_cancelled' || e.code == GoogleSignInExceptionCode.canceled.toString()) {
        return "cancelled";
      }
      return "GoogleSignInException: ${e.description ?? e.toString()}";
    } catch (e, stack) {
      debugPrint('Other error during Google Sign-In: $e');
      debugPrint('Stacktrace: $stack');
      return "Error: $e";
    }
  }
}
