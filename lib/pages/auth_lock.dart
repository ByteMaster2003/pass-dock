import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import 'package:pass_dock/services/auth_service.dart';
import 'package:pass_dock/utils/snack_bar.dart';
import 'package:pass_dock/widgets/theme_icon.dart';

class AppLockScreen extends StatefulWidget {
  const AppLockScreen({super.key});

  @override
  State<AppLockScreen> createState() => _AppLockScreenState();
}

class _AppLockScreenState extends State<AppLockScreen> {
  bool isAuthenticating = false;

  Future<void> _authenticate(BuildContext context) async {
    setState(() {
      isAuthenticating = true;
    });
    try {
      final LocalAuthentication auth = LocalAuthentication();
      final bool hasSecurity = await auth.isDeviceSupported();

      if (hasSecurity) {
        final bool didAuthenticate = await auth.authenticate(
          localizedReason: 'unlock the app',
        );

        if (didAuthenticate) {
          AuthLockService().unlockApp();
        } else {
          if (context.mounted) {
            showSnackBar(
              context,
              Text(
                "Authentication Failed!",
                style: TextStyle(color: Colors.white),
              ),
              color: Colors.red.shade900,
            );
          }
        }
      } else {
        AuthLockService().unlockApp();
      }
    } catch (e) {
      if (context.mounted) {
        showSnackBar(
          context,
          Text("Authentication Failed!", style: TextStyle(color: Colors.white)),
          color: Colors.red.shade900,
        );
      }
    } finally {
      setState(() {
        isAuthenticating = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    double deviceWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(
        actionsPadding: EdgeInsets.only(right: 10.0),
        actions: [ThemeIcon()],
      ),
      body: Center(
        child: Container(
          margin: EdgeInsets.only(top: deviceWidth > 500 ? 50.0 : 0),
          padding: const EdgeInsets.all(20.0),
          width: deviceWidth > 500 ? 500 : null,
          child: Column(
            spacing: 20.0,
            children: [
              Text('App is Locked', style: TextStyle(fontSize: 24)),
              if (isAuthenticating) CircularProgressIndicator(),
              if (!isAuthenticating)
                ElevatedButton(
                  onPressed: () => _authenticate(context),
                  child: Text("Unlock"),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
