import 'package:flutter/material.dart';
import 'package:pass_dock/widgets/theme_icon.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

class MfaSetupPage extends StatelessWidget {
  final String mfaProvisioningUrl;

  const MfaSetupPage({super.key, required this.mfaProvisioningUrl});

  void openAuthenticator() async {
    final uri = Uri.parse(mfaProvisioningUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  @override
  Widget build(BuildContext context) {
    double deviceWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(title: const Text("MFA Setup"), actions: [ThemeIcon()]),
      body: Container(
        width: double.infinity,
        margin: EdgeInsets.only(top: 100.0),
        child: Column(
          children: [
            Text(
              "Scan this QR code with your authenticator app",
              style: TextStyle(fontSize: 16),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 20),
            Container(
              height: 200,
              color: Colors.grey.shade200,
              child: QrImageView(
                data: mfaProvisioningUrl,
                version: QrVersions.auto,
              ),
            ),
            SizedBox(height: 20),

            // Display Open Auth App button on mobile devices
            if (deviceWidth <= 500)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(
                    onPressed: () => openAuthenticator(),
                    child: Text("Open in Authenticator App"),
                  ),
                  SizedBox(height: 20),
                ],
              ),

            // Button to continue for login
            ElevatedButton(
              onPressed: () {
                Navigator.pushReplacementNamed(context, "/login");
              },
              child: Text("Continue"),
            ),
          ],
        ),
      ),
    );
  }
}
