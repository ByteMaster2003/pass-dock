import 'package:flutter/material.dart';
import 'package:pass_dock/services/auth_service.dart';
import 'package:provider/provider.dart';

import '../data/notifiers.dart';
import '../pages/root.dart';
import '../pages/home.dart';
import '../pages/login.dart';
import '../pages/register.dart';

void main() {
  runApp(
    ChangeNotifierProvider(create: (context) => DataNotifier(), child: MyApp()),
  );
  AuthLockService();
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<DataNotifier>(
      builder: (context, notifier, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          initialRoute: '/',
          routes: {
            '/': (context) => const RootPage(),
            '/login': (context) => const LoginPage(),
            '/register': (context) => const RegisterPage(),
            '/home': (context) => const HomePage(),
          },
          title: 'Pass Dock',
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.blueGrey,
              brightness: notifier.isDarkMode
                  ? Brightness.dark
                  : Brightness.light,
            ),
          ),
        );
      },
    );
  }
}
