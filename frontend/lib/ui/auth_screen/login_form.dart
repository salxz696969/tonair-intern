import 'package:flutter/material.dart';
import 'package:frontend/api/api.dart';
import 'package:frontend/ui/home_screen/home_screen.dart';

import 'primary_button.dart';

class LoginForm extends StatefulWidget {
  final VoidCallback onForgot;
  const LoginForm({super.key, required this.onForgot});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextFormField(
          controller: _emailController,
          decoration: const InputDecoration(
            labelText: "Email",
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _passwordController,
          obscureText: true,
          decoration: const InputDecoration(
            labelText: "Password",
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: widget.onForgot,
            child: const Text("Forgot Password?"),
          ),
        ),
        const Spacer(),
        PrimaryButton(
          text: "Login",
          onTap: () async {
            final success = await API().login(
              _emailController.text,
              _passwordController.text,
            );
            if (success) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const HomeScreen()),
              );
            }
          },
        ),
      ],
    );
  }
}
