import 'package:flutter/material.dart';

import '../pages/auth_lock.dart';
import '../services/auth_service.dart';
import '../services/session_manager.dart';
import './login.dart';
import './home.dart';

class RootPage extends StatelessWidget {
  const RootPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: AuthLockService().isAuthenticated,
      builder: (context, isAuthenticated, child) {
        if (!isAuthenticated) {
          return AppLockScreen();
        } else {
          // return AppLockScreen();

          return FutureBuilder<bool>(
            future: SessionManager().checkSession(), // async check
            builder: (context, snapshot) {
              // while waiting -> show loading spinner
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator());
              }

              // if error -> force login
              if (snapshot.hasError) {
                return LoginPage();
              }

              // once future completes, check result
              final loggedIn = snapshot.data ?? false;
              if (loggedIn) {
                return HomePage();
              } else {
                return LoginPage();
              }
            },
          );
        }
      },
    );
  }
}
