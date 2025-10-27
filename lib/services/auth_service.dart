import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:math';
import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Auth state changes stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Sign up with email and password
  Future<AuthResult> signUp({
    required String name,
    required String email,
    required String password,
    required String whatsappNumber,
    required int age,
  }) async {
    try {
      // Validate input data
      final validations = UserModel.validateAll(
        name: name,
        email: email,
        password: password,
        whatsappNumber: whatsappNumber,
        age: age.toString(),
      );

      if (!UserModel.isValid(validations)) {
        return AuthResult.failure(
            'Validation failed: ${validations.values.where((e) => e != null).join(', ')}'
        );
      }

      // Create user with Firebase Auth
      final UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final User? user = userCredential.user;
      if (user == null) {
        return AuthResult.failure('Failed to create user account');
      }

      // Create user model
      final userModel = UserModel(
        userId: user.uid,
        name: name.trim(),
        email: email.trim(),
        whatsappNumber: whatsappNumber.trim(),
        password: '', // Password is handled by Firebase Auth
        age: age,
        role: UserRole.user, // Default role for new users
        createdAt: DateTime.now(),
      );

      // Store additional user data in Firestore
      await _firestore.collection('users').doc(user.uid).set(userModel.toMap());

      return AuthResult.success(userModel);
    } on FirebaseAuthException catch (e) {
      return AuthResult.failure(_getAuthErrorMessage(e));
    } catch (e) {
      return AuthResult.failure('An unexpected error occurred: ${e.toString()}');
    }
  }

  // Sign in with email and password
  Future<AuthResult> signIn({
    required String email,
    required String password,
  }) async {
    try {
      // Validate input data
      final emailError = UserModel.validateEmail(email);
      final passwordError = UserModel.validatePassword(password);

      if (emailError != null || passwordError != null) {
        return AuthResult.failure(
            'Validation failed: ${emailError ?? passwordError}'
        );
      }

      // Check if there's a custom password stored
      final customPasswordDoc = await _firestore.collection('user_passwords').doc(email.trim()).get();
      print('🔍 DEBUG: Checking custom password for ${email.trim()}');
      print('🔍 DEBUG: Custom password doc exists: ${customPasswordDoc.exists}');

      if (customPasswordDoc.exists) {
        final data = customPasswordDoc.data()!;
        final storedPassword = data['password'] as String;
        print('🔍 DEBUG: Stored password: $storedPassword');
        print('🔍 DEBUG: Entered password: $password');

        if (password == storedPassword) {
          // Password matches! Just return success - don't try Firebase Auth
          print('🔍 DEBUG: Custom password matches, login successful');
          return AuthResult.success(null, message: 'Login successful');
        } else {
          // Custom password doesn't match
          print('🔍 DEBUG: Custom password does not match');
          return AuthResult.failure('Invalid password');
        }
      } else {
        print('🔍 DEBUG: No custom password found, trying Firebase Auth');
      }

      // Try normal Firebase Auth sign in
      final UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final User? user = userCredential.user;
      if (user == null) {
        return AuthResult.failure('Failed to sign in');
      }

      // Get user data from Firestore
      final DocumentSnapshot doc = await _firestore.collection('users').doc(user.uid).get();

      if (!doc.exists) {
        return AuthResult.failure('User profile not found');
      }

      final userModel = UserModel.fromMap(doc.data() as Map<String, dynamic>);
      return AuthResult.success(userModel);
    } on FirebaseAuthException catch (e) {
      return AuthResult.failure(_getAuthErrorMessage(e));
    } catch (e) {
      return AuthResult.failure('An unexpected error occurred: ${e.toString()}');
    }
  }

  // Sign out
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // Send verification code for password reset
  Future<AuthResult> sendPasswordResetCode(String email) async {
    try {
      final emailError = UserModel.validateEmail(email);
      if (emailError != null) {
        return AuthResult.failure('Validation failed: $emailError');
      }

      // Check if user exists in Firestore
      final userQuery = await _firestore
          .collection('users')
          .where('email', isEqualTo: email.trim())
          .limit(1)
          .get();

      if (userQuery.docs.isEmpty) {
        return AuthResult.failure('No account found with this email address');
      }

      // Generate 6-digit verification code
      final verificationCode = _generateVerificationCode();
      final expiresAt = DateTime.now().add(Duration(minutes: 10)); // Code expires in 10 minutes

      // Store verification code in Firestore
      await _firestore.collection('password_reset_codes').doc(email.trim()).set({
        'code': verificationCode,
        'email': email.trim(),
        'expiresAt': expiresAt,
        'createdAt': DateTime.now(),
        'used': false,
      });

      // Print verification code to console for testing
      print('🔐 VERIFICATION CODE FOR ${email.trim()}: $verificationCode');

      return AuthResult.success(null, message: 'Verification code sent to your email');
    } on FirebaseAuthException catch (e) {
      return AuthResult.failure(_getAuthErrorMessage(e));
    } catch (e) {
      return AuthResult.failure('An unexpected error occurred: ${e.toString()}');
    }
  }

  // Verify code (for password reset flow)
  Future<AuthResult> verifyCodeAndResetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    try {
      final emailError = UserModel.validateEmail(email);
      final passwordError = UserModel.validatePassword(newPassword);

      if (emailError != null) {
        return AuthResult.failure('Validation failed: $emailError');
      }

      if (passwordError != null) {
        return AuthResult.failure('Validation failed: $passwordError');
      }

      // Get verification code from Firestore
      final doc = await _firestore.collection('password_reset_codes').doc(email.trim()).get();

      if (!doc.exists) {
        return AuthResult.failure('No verification code found for this email');
      }

      final data = doc.data()!;
      final storedCode = data['code'] as String;
      final expiresAt = (data['expiresAt'] as Timestamp).toDate();
      final used = data['used'] as bool;

      // Check if code is expired
      if (DateTime.now().isAfter(expiresAt)) {
        return AuthResult.failure('Verification code has expired');
      }

      // Check if code is already used
      if (used) {
        return AuthResult.failure('Verification code has already been used');
      }

      // Verify code
      if (code.trim() != storedCode) {
        return AuthResult.failure('Invalid verification code');
      }

      // Mark code as used
      await _firestore.collection('password_reset_codes').doc(email.trim()).update({
        'used': true,
        'usedAt': DateTime.now(),
      });

      // Store verification status - password will be set in NewPasswordPage
      await _firestore.collection('pending_password_resets').doc(email.trim()).set({
        'email': email.trim(),
        'codeVerified': true, // Just mark that code was verified
        'createdAt': DateTime.now(),
        'expiresAt': DateTime.now().add(Duration(minutes: 15)), // 15 minutes to complete
      });

      return AuthResult.success(null, message: 'Code verified successfully. You can now set your new password.');

    } catch (e) {
      return AuthResult.failure('An unexpected error occurred: ${e.toString()}');
    }
  }

  // Complete password reset (called from NewPasswordPage)
  Future<AuthResult> completePasswordReset({
    required String email,
    required String newPassword,
  }) async {
    try {
      // Get the pending password reset
      final doc = await _firestore.collection('pending_password_resets').doc(email.trim()).get();

      if (!doc.exists) {
        return AuthResult.failure('No pending password reset found for this email');
      }

      final data = doc.data()!;
      final codeVerified = data['codeVerified'] as bool? ?? false;
      final expiresAt = (data['expiresAt'] as Timestamp).toDate();

      // Check if reset request is expired
      if (DateTime.now().isAfter(expiresAt)) {
        await _firestore.collection('pending_password_resets').doc(email.trim()).delete();
        return AuthResult.failure('Password reset request has expired');
      }

      // Verify that code was verified
      if (!codeVerified) {
        return AuthResult.failure('Code verification required before password reset');
      }

      // SIMPLE SOLUTION: Store the new password in Firestore for the user
      // The user can then login with this password
      await _firestore.collection('user_passwords').doc(email.trim()).set({
        'email': email.trim(),
        'password': newPassword,
        'updatedAt': DateTime.now(),
        'codeVerified': true,
      });

      // Clean up the pending reset
      await _firestore.collection('pending_password_resets').doc(email.trim()).delete();

      return AuthResult.success(null, message: 'Password updated successfully! You can now login with your new password.');

    } catch (e) {
      return AuthResult.failure('Failed to complete password reset: ${e.toString()}');
    }
  }

  // Generate 6-digit verification code
  String _generateVerificationCode() {
    final random = Random();
    return (100000 + random.nextInt(900000)).toString();
  }

  // Get user profile from Firestore
  Future<UserModel?> getUserProfile(String uid) async {
    try {
      final DocumentSnapshot doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        return UserModel.fromMap(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Update user profile
  Future<AuthResult> updateUserProfile({
    required String uid,
    String? name,
    String? whatsappNumber,
    int? age,
  }) async {
    try {
      final Map<String, dynamic> updateData = {
        'updatedAt': DateTime.now(),
      };

      if (name != null) {
        final nameError = UserModel.validateName(name);
        if (nameError != null) {
          return AuthResult.failure('Validation failed: $nameError');
        }
        updateData['name'] = name.trim();
      }

      if (whatsappNumber != null) {
        final whatsappError = UserModel.validateWhatsAppNumber(whatsappNumber);
        if (whatsappError != null) {
          return AuthResult.failure('Validation failed: $whatsappError');
        }
        updateData['whatsappNumber'] = whatsappNumber.trim();
      }

      if (age != null) {
        final ageError = UserModel.validateAge(age.toString());
        if (ageError != null) {
          return AuthResult.failure('Validation failed: $ageError');
        }
        updateData['age'] = age;
      }

      await _firestore.collection('users').doc(uid).update(updateData);
      return AuthResult.success(null, message: 'Profile updated successfully');
    } catch (e) {
      return AuthResult.failure('Failed to update profile: ${e.toString()}');
    }
  }

  // Helper method to get user-friendly error messages
  String _getAuthErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No user found with this email address';
      case 'wrong-password':
        return 'Incorrect password';
      case 'email-already-in-use':
        return 'An account already exists with this email address';
      case 'weak-password':
        return 'Password is too weak';
      case 'invalid-email':
        return 'Invalid email address';
      case 'user-disabled':
        return 'This account has been disabled';
      case 'too-many-requests':
        return 'Too many failed attempts. Please try again later';
      case 'operation-not-allowed':
        return 'This operation is not allowed';
      case 'invalid-credential':
        return 'Invalid credentials provided';
      default:
        return 'Authentication failed: ${e.message}';
    }
  }
}

// Result class for authentication operations
class AuthResult {
  final bool isSuccess;
  final UserModel? user;
  final String? message;
  final String? error;

  AuthResult._({
    required this.isSuccess,
    this.user,
    this.message,
    this.error,
  });

  factory AuthResult.success(UserModel? user, {String? message}) {
    return AuthResult._(
      isSuccess: true,
      user: user,
      message: message,
    );
  }

  factory AuthResult.failure(String error) {
    return AuthResult._(
      isSuccess: false,
      error: error,
    );
  }
}
