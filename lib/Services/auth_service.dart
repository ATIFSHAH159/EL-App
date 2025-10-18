import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class AuthService {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;

  // Check if Firebase is initialized
  Future<bool> isFirebaseInitialized() async {
    try {
      await Firebase.initializeApp();
      return true;
    } catch (e) {
      print('Firebase initialization error: $e');
      return false;
    }
  }

  // Get current user
  User? get currentUser => _firebaseAuth.currentUser;

  // Stream of auth state changes
  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  // Sign up with email and password
  Future<UserCredential?> signUp({
    required String email,
    required String password,
    required String fullName,
  }) async {
    try {
      // Create user account
      UserCredential userCredential = await _firebaseAuth
          .createUserWithEmailAndPassword(email: email, password: password);

      // Update user profile with full name
      await userCredential.user?.updateDisplayName(fullName);
      await userCredential.user?.reload();

      // Get FCM token for this device (with error handling)
      String? fcmToken;
      try {
        fcmToken = await _firebaseMessaging.getToken();
        print('📱 FCM Token: $fcmToken');
      } catch (e) {
        print('⚠️ FCM Token error (non-critical): $e');
        fcmToken = null;
      }

      // Save user details to Firestore
      await _saveUserToFirestore(
        userId: userCredential.user!.uid,
        email: email,
        fullName: fullName,
        fcmToken: fcmToken ?? '',
      );

      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw 'An unexpected error occurred: $e';
    }
  }

  // Login with email and password
  Future<UserCredential?> login({
    required String email,
    required String password,
  }) async {
    try {
      print('🔐 Firebase Auth attempting login for: $email');
      print('🔐 FirebaseAuth instance: $_firebaseAuth');

      UserCredential userCredential = await _firebaseAuth
          .signInWithEmailAndPassword(email: email, password: password);

      print(
        '✅ Firebase Auth login successful for: ${userCredential.user?.email}',
      );

      // Update FCM token on login (with error handling)
      try {
        final fcmToken = await _firebaseMessaging.getToken();
        if (fcmToken != null) {
          await _updateUserFCMToken(
            userId: userCredential.user!.uid,
            fcmToken: fcmToken,
          );
        }
      } catch (e) {
        print('⚠️ FCM Token error on login (non-critical): $e');
      }

      return userCredential;
    } on FirebaseAuthException catch (e) {
      print('❌ Firebase Auth Exception: ${e.code} - ${e.message}');
      throw _handleAuthException(e);
    } catch (e) {
      print('❌ Unexpected error in login: $e');
      throw 'An unexpected error occurred: $e';
    }
  }

  // Send password reset email
  Future<void> sendPasswordResetEmail({required String email}) async {
    try {
      print('📧 Attempting to send password reset email to: $email');
      print('📧 FirebaseAuth instance: $_firebaseAuth');

      await _firebaseAuth.sendPasswordResetEmail(email: email);

      print('✅ Password reset email sent successfully to: $email');
    } on FirebaseAuthException catch (e) {
      print('❌ Firebase Auth Exception: ${e.code} - ${e.message}');
      throw _handleAuthException(e);
    } catch (e) {
      print('❌ Unexpected error in password reset: $e');
      throw 'An unexpected error occurred: $e';
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await _firebaseAuth.signOut();
    } catch (e) {
      throw 'Error signing out: $e';
    }
  }

  // Handle Firebase Auth exceptions
  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'weak-password':
        return 'The password provided is too weak.';
      case 'email-already-in-use':
        return 'An account already exists for that email.';
      case 'invalid-email':
        return 'The email address is not valid.';
      case 'user-disabled':
        return 'This user account has been disabled.';
      case 'user-not-found':
        return 'No user found for that email.';
      case 'wrong-password':
        return 'Wrong password provided for that user.';
      case 'operation-not-allowed':
        return 'Email/password accounts are not enabled.';
      case 'too-many-requests':
        return 'Too many login attempts. Please try again later.';
      default:
        return 'Authentication error: ${e.message}';
    }
  }

  // Validate email format
  bool isValidEmail(String email) {
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    return emailRegex.hasMatch(email);
  }

  // Validate password strength
  bool isValidPassword(String password) {
    return password.length >= 6;
  }

  // Save user details to Firestore
  Future<void> _saveUserToFirestore({
    required String userId,
    required String email,
    required String fullName,
    required String fcmToken,
  }) async {
    try {
      await _firestore.collection('users').doc(userId).set({
        'uid': userId,
        'email': email,
        'fullName': fullName,
        'fcmToken': fcmToken,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      print('✅ User saved to Firestore: $email');
    } catch (e) {
      print('❌ Error saving user to Firestore: $e');
      rethrow;
    }
  }

  // Update user FCM token
  Future<void> _updateUserFCMToken({
    required String userId,
    required String fcmToken,
  }) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        'fcmToken': fcmToken,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      print('✅ FCM token updated for user: $userId');
    } catch (e) {
      print('❌ Error updating FCM token: $e');
    }
  }

  // Get user details from Firestore
  Future<Map<String, dynamic>?> getUserDetails(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      if (doc.exists) {
        return doc.data();
      }
      return null;
    } catch (e) {
      print('❌ Error getting user details: $e');
      return null;
    }
  }
}
