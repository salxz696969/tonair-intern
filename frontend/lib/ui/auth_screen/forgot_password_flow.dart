import 'package:flutter/material.dart';
import 'package:frontend/ui/home_screen/home_screen.dart';

import 'primary_button.dart';
import 'package:frontend/api/api.dart';

class ForgotPasswordFlow extends StatefulWidget {
  final VoidCallback onBackToLogin;
  const ForgotPasswordFlow({super.key, required this.onBackToLogin});

  @override
  State<ForgotPasswordFlow> createState() => _ForgotPasswordFlowState();
}

enum ForgotStep { email, otpAndPassword }

class _ForgotPasswordFlowState extends State<ForgotPasswordFlow> {
  ForgotStep step = ForgotStep.email;
  final _emailController = TextEditingController();
  final _otpController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _otpController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void nextStep() {
    setState(() {
      if (step == ForgotStep.email) {
        step = ForgotStep.otpAndPassword;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: InkWell(
            onTap: () => {
              if (step == ForgotStep.email)
                {widget.onBackToLogin()}
              else if (step == ForgotStep.otpAndPassword)
                {setState(() => step = ForgotStep.email)},
            },
            child: const Icon(Icons.arrow_back_ios, color: Colors.black),
          ),
        ),
        const SizedBox(height: 20),
        if (step == ForgotStep.email) ...[
          TextFormField(
            controller: _emailController,
            decoration: const InputDecoration(
              labelText: "Enter your email",
              border: OutlineInputBorder(),
            ),
          ),
          const Spacer(),
          PrimaryButton(
            text: "Send OTP",
            onTap: () async {
              final success = await API().forgetPassword(
                _emailController.text.trim(),
              );
              if (success) {
                nextStep();
              }
            },
          ),
        ] else if (step == ForgotStep.otpAndPassword) ...[
          TextFormField(
            controller: _otpController,
            decoration: const InputDecoration(
              labelText: "Enter OTP",
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _passwordController,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: "New Password",
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _confirmPasswordController,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: "Confirm Password",
              border: OutlineInputBorder(),
            ),
          ),
          const Spacer(),
          PrimaryButton(
            text: "Reset Password",
            onTap: () async {
              await API().resetPassword(
                _emailController.text.trim(),
                _otpController.text.trim(),
                _passwordController.text,
              );
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => HomeScreen()),
              );
            },
          ),
        ],
        const SizedBox(height: 12),
      ],
    );
  }
}
