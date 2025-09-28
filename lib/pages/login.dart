import 'package:flutter/material.dart';
import 'package:pass_dock/services/session_manager.dart';
import 'package:pass_dock/widgets/theme_icon.dart';
import '../services/api_service.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPage();
}

class _LoginPage extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _mfaCode = TextEditingController();
  bool _loading = false;
  String? _error;

  void _login() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final email = _emailController.text.trim();
      final password = _passwordController.text;
      final mfaCode = _mfaCode.text.trim();

      // Call backend
      var res = await ApiService.post(
        "/login",
        {'email': email, 'password': password, 'mfa_code': mfaCode},
        {'Content-Type': "application/json"},
      );

      bool? status = res['success'];
      if (status != null && status) {
        await SessionManager.saveTokens(
          res['access_token'],
          res['enc_vault_key'],
          password,
          res['iv'],
        );
        if (mounted) Navigator.pushReplacementNamed(context, "/home");
      } else {
        setState(() {
          _error = res['message'] ?? "Something Went Wrong!";
        });
      }
    } catch (e) {
      setState(() {
        _error = "Something went wrong!";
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
        title: const Text("Login"),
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

              // MFA Code field
              TextField(
                controller: _mfaCode,
                decoration: InputDecoration(
                  labelText: "MFA Code",
                  border: OutlineInputBorder(),
                ),
                maxLength: 6,
                keyboardType: TextInputType.number,
              ),

              if (_error != null)
                Text(
                  _error!,
                  style: TextStyle(
                    color: const Color.fromARGB(255, 235, 19, 4),
                  ),
                ),

              _loading
                  ? CircularProgressIndicator()
                  : ElevatedButton(onPressed: _login, child: Text("Login")),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("Don't have an account?"),
                  TextButton(
                    onPressed: () {
                      Navigator.pushReplacementNamed(context, "/register");
                    },
                    child: Text("Register here"),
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
