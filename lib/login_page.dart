import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'login_page_stub.dart'
    if (dart.library.js_interop) 'package:google_sign_in_web/web_only.dart'
    as web;

import 'data.dart';
import 'google_login.dart';
import 'help_page.dart';
import 'home_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  StreamSubscription<GoogleSignInAuthenticationEvent>? subscription;

  bool isLoading = false;
  bool hasNavigated = false;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();

    subscription = GoogleSignIn.instance.authenticationEvents.listen(
      (event) {
        if (event is GoogleSignInAuthenticationEventSignIn) {
          _loginSuccess(event.user);
        }
      },
      onError: (error) {
        if (mounted) {
          setState(() {
            isLoading = false;
            errorMessage = 'Google Login gagal: $error';
          });
        }
      },
    );
  }

  Future<void> _signIn() async {
    if (isLoading) {
      return;
    }
    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    try {
      await initializeGoogle();
      if (GoogleSignIn.instance.supportsAuthenticate()) {
        final account = await GoogleSignIn.instance.authenticate();

        await _loginSuccess(account);
      } else {
        throw StateError(
          'Gunakan tombol Google pada browser, atau jalankan di Android.',
        );
      }
    } catch (error) {
      hasNavigated = false;

      if (mounted) {
        setState(() {
          isLoading = false;
          errorMessage = googleLoginError(error);
        });
      }
    }
  }

  Future<void> _loginSuccess(GoogleSignInAccount account) async {
    if (!mounted || hasNavigated) {
      return;
    }

    hasNavigated = true;

    try {
      await acceptGoogleAccount(account);

      if (!mounted) {
        return;
      }

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => HomePage()),
      );
    } catch (error) {
      hasNavigated = false;

      if (mounted) {
        setState(() {
          isLoading = false;
          errorMessage = 'Gagal memuat data akun: $error';
        });
      }
    }
  }

  @override
  void dispose() {
    subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    AppScope.watch(context);
    return Scaffold(
      backgroundColor: pinkBackground,
      appBar: AppBar(backgroundColor: pinkPastel, actions: [HelpAction()]),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.local_cafe_rounded, size: 75, color: roseMain),
                SizedBox(height: 15),
                Text(appName, style: brandStyle(55, roseMain)),
                SizedBox(height: 10),
                Text(
                  'A little sweetness in every moment.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: textSoft, fontSize: 14),
                ),
                SizedBox(height: 45),
                Text(
                  'Welcome to Cherinette!',
                  style: TextStyle(
                    color: textDark,
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  'Sign in to enjoy your sweet experience.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: textSoft, fontSize: 14),
                ),
                SizedBox(height: 30),
                if (kIsWeb && !googleReady)
                  OutlinedButton(
                    onPressed: () async {
                      try {
                        await initializeGoogle();
                      } catch (error) {
                        errorMessage = googleLoginError(error);
                      }
                      if (mounted) {
                        setState(() {});
                      }
                    },
                    child: Text('Hubungkan Google'),
                  )
                else if (kIsWeb)
                  SizedBox(width: 280, height: 48, child: web.renderButton())
                else
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: isLoading ? null : _signIn,
                      icon: Icon(Icons.g_mobiledata),
                      label: Text(
                        'Continue with Google',
                        style: TextStyle(fontSize: 15),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: roseMain,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                if (isLoading) ...[
                  SizedBox(height: 20),
                  CircularProgressIndicator(color: roseMain),
                ],
                if (googleStartupError.isNotEmpty && errorMessage.isEmpty)
                  Padding(
                    padding: EdgeInsets.only(top: 16),
                    child: Text(
                      googleStartupError,
                      style: TextStyle(color: textSoft),
                    ),
                  ),
                if (errorMessage.isNotEmpty) ...[
                  SizedBox(height: 20),
                  Text(
                    errorMessage,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.red, fontSize: 12),
                  ),
                ],
                SizedBox(height: 16),
                TextButton(
                  onPressed: () async {
                    await app.useGuest();
                    if (!context.mounted) {
                      return;
                    }
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => HomePage()),
                    );
                  },
                  child: Text(
                    'Lanjut sebagai Guest',
                    style: TextStyle(color: roseDark),
                  ),
                ),
                SizedBox(height: 35),
                Text(
                  'Discover desserts from around the world.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: textSoft, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
