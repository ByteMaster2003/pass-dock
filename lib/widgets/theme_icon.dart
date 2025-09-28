import 'package:flutter/material.dart';
import 'package:pass_dock/data/notifiers.dart';
import 'package:provider/provider.dart';

class ThemeIcon extends StatelessWidget {
  const ThemeIcon({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<DataNotifier>(
      builder: (context, notifier, child) {
        return IconButton(
          onPressed: () => notifier.setDarkMode = !notifier.isDarkMode,
          icon: Icon(notifier.isDarkMode ? Icons.light_mode : Icons.dark_mode),
        );
      },
    );
  }
}
