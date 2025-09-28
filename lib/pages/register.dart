import 'package:flutter/material.dart';
import 'package:pass_dock/widgets/theme_icon.dart';

import '../services/api_service.dart';
import '../utils/crypto.dart';
import 'mfa_setup.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _loading = false;
  String? _error;

  void _register() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final email = _emailController.text.trim();
      final password = _passwordController.text;

      // Generate vault key
      final vaultKey = CryptoUtil.generateVaultKey();

      // Encrypt vault key with password
      final result = CryptoUtil.encryptVaultKey(vaultKey, password);

      // Call The API
      var res = await ApiService.post(
        "/register",
        {
          'email': email,
          'password': password,
          'enc_vault_key': result['enc_vault_key'],
          'iv': result['iv'],
        },
        {'Content-Type': "application/json"},
      );

      bool? status = res['success'];
      if (status != null && status) {
        String mfaProvisioningUrl = res['mfa_provisioning_url'];

        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  MfaSetupPage(mfaProvisioningUrl: mfaProvisioningUrl),
            ),
          );
        }
      } else {
        setState(() {
          _error = res['message'] ?? "Something Went Wrong!";
        });
      }
    } catch (e) {
      setState(() {
        _error = e.toString();
      });
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    double deviceWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Register"),
        actionsPadding: EdgeInsets.only(right: 10.0),
        actions: [ThemeIcon()],
      ),
      body: Center(
        child: Container(
          margin: EdgeInsets.only(top: deviceWidth > 500 ? 50.0 : 0),
          padding: const EdgeInsets.all(20.0),
          width: deviceWidth > 500 ? 500 : null,
          child: Column(
            children: [
              // Email field
              TextField(
                controller: _emailController,
                decoration: InputDecoration(
                  labelText: "Email",
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
              SizedBox(height: 10.0),

              // Password field
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: "Password",
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.visiblePassword,
              ),

              SizedBox(height: 10.0),
              if (_error != null)
                Text(_error!, style: TextStyle(color: Colors.red)),

              _loading
                  ? CircularProgressIndicator()
                  : ElevatedButton(
                      onPressed: _register,
                      child: Text("Register"),
                    ),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("Already have an account?"),
                  TextButton(
                    onPressed: () {
                      Navigator.pushReplacementNamed(context, "/login");
                    },
                    child: Text("Login here"),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
