import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../core/config/app_config.dart';
import '../models/user_model.dart';

/// Authentication service for AIM Academy.
///
/// Handles Firebase Auth, dev admin bypass, Firestore user CRUD,
/// and role-based navigation.
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Generates an internal email from a student ID.
  /// Used for Firebase Auth when real email is not required.
  String _studentIdToEmail(String studentId) {
    return AppConfig.studentIdToEmail(studentId);
  }

  /// Attempts to login with a Student ID and password.
  ///
  /// Returns a map with:
  /// - `success` (bool)
  /// - `role` (String?) — the user's role if login succeeded
  /// - `user` (AppUser?) — the Firestore user document
  /// - `error` (String?) — error message if any
  Future<Map<String, dynamic>> login(
      String studentId, String password) async {
    try {
      // 1. Temporary dev admin bypass
      if (AppConfig.developmentMode &&
          studentId.trim() == AppConfig.devAdminId) {
        debugPrint('[AuthService] Dev admin bypass activated for ID: 2525');
        return {
          'success': true,
          'role': 'admin',
          'user': AppUser(
            uid: 'dev-admin-2525',
            name: 'Dev Admin',
            email: '2525@aimacademy.local',
            studentId: '2525',
            role: 'admin',
            status: 'approved',
            createdAt: DateTime.now(),
          ),
          'error': null,
        };
      }

      // 2. Normal Firebase Auth login
      final email = _studentIdToEmail(studentId);
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final uid = userCredential.user!.uid;

      // 3. Fetch user document from Firestore
      debugPrint('[AuthService] 🔍 FETCH users/$uid from Firestore...');
      final doc = await _firestore.collection('users').doc(uid).get();
      debugPrint('[AuthService] ✅ FETCH users/$uid completed. exists=${doc.exists}');

      if (!doc.exists) {
        await _auth.signOut();
        return {
          'success': false,
          'role': null,
          'user': null,
          'error': 'User profile not found. Please contact administration.',
        };
      }

      final appUser = AppUser.fromFirestore(doc.data()!, uid);

      return {
        'success': true,
        'role': appUser.role,
        'user': appUser,
        'error': null,
      };
    } on FirebaseAuthException catch (e) {
      String message;
      switch (e.code) {
        case 'user-not-found':
          message = 'No account found with this Student ID.';
          break;
        case 'wrong-password':
          message = 'Incorrect password. Please try again.';
          break;
        case 'invalid-credential':
          message = 'Invalid Student ID or password.';
          break;
        case 'too-many-requests':
          message = 'Too many attempts. Please try again later.';
          break;
        default:
          message = 'Login failed. Please try again.';
      }
      return {
        'success': false,
        'role': null,
        'user': null,
        'error': message,
      };
    } catch (e) {
      return {
        'success': false,
        'role': null,
        'user': null,
        'error': 'An unexpected error occurred. Please try again.',
      };
    }
  }

  /// Registers a new student account.
  ///
  /// Automatically generates the internal email from student ID,
  /// creates the Firebase Auth user, and stores the profile in Firestore.
  /// Role defaults to 'student' and status to 'pending'.
  Future<Map<String, dynamic>> register({
    required String studentId,
    required String password,
    required String name,
    required String className,
    required String section,
    required String dateOfBirth,
    required String fatherName,
    required String motherName,
    String? studentMobile,
    required String fatherMobile,
    String? motherMobile,
  }) async {
    try {
      final email = _studentIdToEmail(studentId);

      // Create Firebase Auth user
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final uid = userCredential.user!.uid;

      // Build Firestore user document
      final appUser = AppUser(
        uid: uid,
        name: name,
        email: email,
        studentId: studentId,
        role: 'student',
        status: 'pending',
        className: className,
        section: section,
        createdAt: DateTime.now(),
      );

      final data = appUser.toFirestore();
      data['dateOfBirth'] = dateOfBirth;
      data['fatherName'] = fatherName;
      data['motherName'] = motherName;
      data['fatherMobile'] = fatherMobile;
      if (studentMobile != null && studentMobile.isNotEmpty) {
        data['studentMobile'] = studentMobile;
      }
      if (motherMobile != null && motherMobile.isNotEmpty) {
        data['motherMobile'] = motherMobile;
      }

      // Save to Firestore
      debugPrint('[AuthService] 📤 WRITE users/$uid to Firestore (register student)...');
      await _firestore.collection('users').doc(uid).set(data);
      debugPrint('[AuthService] ✅ WRITE users/$uid completed (register student).');

      // Sign out after registration so user must login
      await _auth.signOut();

      return {
        'success': true,
        'error': null,
        'user': appUser,
      };
    } on FirebaseAuthException catch (e) {
      String message;
      switch (e.code) {
        case 'email-already-in-use':
          message = 'This Student ID is already registered.';
          break;
        case 'weak-password':
          message = 'Password is too weak. Use at least 6 characters.';
          break;
        case 'invalid-email':
          message = 'Invalid Student ID format.';
          break;
        default:
          message = 'Registration failed. Please try again.';
      }
      return {
        'success': false,
        'error': message,
        'user': null,
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'An unexpected error occurred. Please try again.',
        'user': null,
      };
    }
  }

  /// Signs out the current Firebase user.
  Future<void> signOut() async {
    await _auth.signOut();
  }

  /// Determines the destination screen name based on role and status.
  static String getDestinationScreen({
    required String role,
    required String status,
  }) {
    if (role == 'admin') return 'adminDashboard';
    // Teachers must be approved before accessing their dashboard.
    if (role == 'teacher' && status == 'approved') return 'teacherDashboard';
    if (role == 'teacher' && status == 'pending') return 'waitingApproval';
    if (role == 'teacher' && status == 'rejected') return 'rejected';
    if (role == 'student' && status == 'approved') return 'studentDashboard';
    if (role == 'student' && status == 'pending') return 'waitingApproval';
    if (status == 'rejected') return 'rejected';
    return 'waitingApproval';
  }
}
