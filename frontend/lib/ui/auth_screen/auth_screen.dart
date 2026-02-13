import 'package:flutter/material.dart';

import 'forgot_password_flow.dart';
import 'login_form.dart';
import 'signup_form.dart';

enum AuthMode { login, signup, forgot }

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  AuthMode mode = AuthMode.login;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Intern Project', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.blue,
      ),
      body: SizedBox(
        width: double.infinity,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              if (mode != AuthMode.forgot)
                Container(
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () => setState(() => mode = AuthMode.login),
                          child: Container(
                            decoration: BoxDecoration(
                              color: mode == AuthMode.login
                                  ? Colors.blue
                                  : null,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              "Login",
                              style: TextStyle(
                                color: mode == AuthMode.login
                                    ? Colors.white
                                    : Colors.black,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: InkWell(
                          onTap: () => setState(() => mode = AuthMode.signup),
                          child: Container(
                            decoration: BoxDecoration(
                              color: mode == AuthMode.signup
                                  ? Colors.blue
                                  : null,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              "Sign Up",
                              style: TextStyle(
                                color: mode == AuthMode.signup
                                    ? Colors.white
                                    : Colors.black,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              Expanded(
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    if (mode == AuthMode.login)
                      Expanded(
                        child: LoginForm(
                          onForgot: () =>
                              setState(() => mode = AuthMode.forgot),
                        ),
                      )
                    else if (mode == AuthMode.signup)
                      Expanded(child: const SignupForm())
                    else
                      Expanded(
                        child: ForgotPasswordFlow(
                          onBackToLogin: () =>
                              setState(() => mode = AuthMode.login),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
