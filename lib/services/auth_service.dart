import 'dart:async';
import 'package:flutter/widgets.dart';

// 1. Define the timer duration
const Duration inactivityTimeout = Duration(seconds: 300);

class AuthLockService with WidgetsBindingObserver {
  late Timer _inactivityTimer;
  final ValueNotifier<bool> isAuthenticated = ValueNotifier(false);

  // Singleton pattern for easy access (optional, but common)
  static final AuthLockService _instance = AuthLockService._internal();
  factory AuthLockService() => _instance;
  AuthLockService._internal() {
    WidgetsBinding.instance.addObserver(this);
    _inactivityTimer = Timer(Duration(seconds: 1), () {});
  }

  void _startTimer() {
    _inactivityTimer = Timer(inactivityTimeout, () {
      if (isAuthenticated.value) isAuthenticated.value = false;
    });
  }

  void _cancelTimer() => _inactivityTimer.cancel();
  void unlockApp() => isAuthenticated.value = true;

  // Dispose method to clean up (call this when the app closes)
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cancelTimer();
  }

  // Handle app lifecycle events
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      _startTimer();
    } else if (state == AppLifecycleState.resumed) {
      _cancelTimer();
    }
  }
}
