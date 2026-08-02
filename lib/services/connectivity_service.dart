import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/theme/app_colors.dart';

/// Simple connectivity checker for AIM Academy.
///
/// Avoids a perpetual polling timer. Connectivity is checked on demand:
///   - once when the banner mounts,
///   - when the app returns to the foreground (lifecycle),
///   - on a short retry interval ONLY while offline (to detect recovery).
class ConnectivityService {
  static final ConnectivityService _instance = ConnectivityService._();
  factory ConnectivityService() => _instance;
  ConnectivityService._();

  bool _isConnected = true;
  bool _isChecking = false;
  Timer? _retryTimer;

  /// Interval used to probe for recovery while offline.
  static const Duration _offlineRetryInterval = Duration(seconds: 10);

  bool get isConnected => _isConnected;

  /// Performs an immediate connectivity check. No periodic polling is started.
  Future<bool> checkNow() => _checkConnectivity();

  /// Ensures the offline-recovery retry timer is active when disconnected
  /// (and cancels it when connectivity is restored).
  void startMonitoring() {
    _ensureRetryTimer();
  }

  void _ensureRetryTimer() {
    if (_isConnected) {
      _retryTimer?.cancel();
      _retryTimer = null;
      return;
    }
    _retryTimer ??= Timer.periodic(_offlineRetryInterval, (_) {
      _checkConnectivity();
    });
  }

  /// Checks connectivity by attempting to reach a reliable host.
  Future<bool> _checkConnectivity() async {
    if (_isChecking) return _isConnected;
    _isChecking = true;

    try {
      final result = await InternetAddress.lookup('google.com')
          .timeout(const Duration(seconds: 5));
      _isConnected = result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } on SocketException {
      _isConnected = false;
    } on TimeoutException {
      _isConnected = false;
    } catch (e) {
      _isConnected = false;
    }

    _isChecking = false;
    _ensureRetryTimer();
    return _isConnected;
  }

  /// Stops the retry timer.
  void stopMonitoring() {
    _retryTimer?.cancel();
    _retryTimer = null;
  }

  /// Disposes the timer.
  void dispose() {
    stopMonitoring();
  }
}

/// A widget that shows a connectivity banner when offline.
class ConnectivityBanner extends StatefulWidget {
  final Widget child;

  const ConnectivityBanner({super.key, required this.child});

  @override
  State<ConnectivityBanner> createState() => _ConnectivityBannerState();
}

class _ConnectivityBannerState extends State<ConnectivityBanner>
    with WidgetsBindingObserver {
  final _connectivity = ConnectivityService();
  bool _offline = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _check();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Re-check connectivity whenever the app returns to the foreground.
    if (state == AppLifecycleState.resumed) {
      _check();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _connectivity.dispose();
    super.dispose();
  }

  Future<void> _check() async {
    final connected = await _connectivity.checkNow();
    if (mounted) {
      setState(() => _offline = !connected);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (_offline)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: AppColors.accentPink.withValues(alpha: 0.9),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.wifi_off_rounded,
                    color: Colors.white, size: 16),
                const SizedBox(width: 8),
                Text(
                  'No internet connection',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        Expanded(child: widget.child),
      ],
    );
  }
}

