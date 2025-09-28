import 'package:flutter/material.dart';
import 'package:pass_dock/services/session_manager.dart';

class LogOutWidget extends StatelessWidget {
  const LogOutWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: () {
        SessionManager.clear();
        Navigator.pushReplacementNamed(context, "/login");
      },
      style: ElevatedButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4.0)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        spacing: 10.0,
        children: [Icon(Icons.exit_to_app), Text("LogOut")],
      ),
    );
  }
}
