import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'core/config/app_config.dart';
import 'core/theme/app_colors.dart';
import 'landing_page.dart';
import 'models/user_model.dart';
import 'screens/admin_dashboard.dart';
import 'screens/rejected_page.dart';
import 'screens/student_dashboard.dart';
import 'screens/teacher_dashboard.dart';
import 'screens/waiting_page.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _scaleAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutBack,
    );

    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);

    _controller.forward();

    // Check auto-login after splash delay
    Timer(const Duration(seconds: 2), () {
      _checkAuthAndNavigate();
    });
  }

  Future<void> _checkAuthAndNavigate() async {
    if (!mounted) return;

    // Check if Firebase user is already signed in
    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser != null) {
      // User is signed in — fetch their Firestore data
      try {
        debugPrint('[SplashScreen] 🔍 FETCH users/${currentUser.uid} from Firestore...');
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(currentUser.uid)
            .get();
        debugPrint('[SplashScreen] ✅ FETCH users/${currentUser.uid} completed. exists=${doc.exists}');

        if (doc.exists) {
          final appUser = AppUser.fromFirestore(doc.data()!, currentUser.uid);

          if (!mounted) return;

          Widget destination;
          if (appUser.role == 'admin') {
            destination = AdminDashboard(user: appUser);
          } else if (appUser.role == 'teacher' &&
              appUser.status == 'approved') {
            destination = TeacherDashboard(user: appUser);
          } else if (appUser.role == 'teacher' &&
              (appUser.status == 'pending' || appUser.status == 'rejected')) {
            destination = appUser.status == 'rejected'
                ? const RejectedPage()
                : const WaitingApprovalPage();
          } else if (appUser.role == 'student' &&
              appUser.status == 'approved') {
            destination = StudentDashboard(user: appUser);
          } else if (appUser.role == 'student' &&
              appUser.status == 'pending') {
            destination = const WaitingApprovalPage();
          } else {
            destination = const RejectedPage();
          }

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => destination),
          );
          return;
        }
      } catch (e) {
        // Firestore fetch failed — go to login
        await FirebaseAuth.instance.signOut();
      }
    }

    // Dev mode auto-login (if enabled, skip to landing page)
    if (AppConfig.developmentMode) {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LandingPage()),
      );
      return;
    }

    // No session — go to landing page
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LandingPage()),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: AppColors.backgroundGradient,
        ),
        child: Center(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: ScaleTransition(
              scale: _scaleAnimation,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.white.withValues(alpha: 0.25),
                          blurRadius: 35,
                          spreadRadius: 6,
                        ),
                      ],
                    ),
                    child: Image.asset(
                      'assets/my-logo.png',
                      width: 145,
                      height: 145,
                    ),
                  ),
                  const SizedBox(height: 30),
                  const Text(
                    'AIM Academy',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Learn • Grow • Achieve',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 17,
                    ),
                  ),
                  const SizedBox(height: 40),
                  const SizedBox(
                    width: 35,
                    height: 35,
                    child: CircularProgressIndicator(
                      color: AppColors.textPrimary,
                      strokeWidth: 3,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
