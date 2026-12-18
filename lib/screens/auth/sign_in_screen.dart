import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';

import '../../navigation/app_routes.dart';
import '../../widgets/auth_ui.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final error = await context.read<AuthProvider>().signIn(
      _email.text.trim(),
      _password.text,
    );
    if (mounted)
      setState(() {
        _busy = false;
        _error = error;
      });
  }

  @override
  Widget build(BuildContext context) => AccountPage(
    title: 'Welcome back',
    subtitle: 'Sign in to WholeMarket',
    showBack: false,
    logo: true,
    child: Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_error != null) AccountError(message: _error!),
          AccountField(
            label: 'EMAIL',
            hint: 'Enter email address',
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            validator: AccountValidators.email,
          ),
          AccountField(
            label: 'PASSWORD',
            hint: 'Enter password',
            controller: _password,
            obscureText: true,
            textInputAction: TextInputAction.done,
            validator: (value) =>
                value == null || value.isEmpty ? 'Password is required.' : null,
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: _busy
                  ? null
                  : () =>
                        Navigator.pushNamed(context, AppRoutes.forgotPassword),
              child: const Text('Forgot password?'),
            ),
          ),
          const SizedBox(height: 20),
          AccountPrimaryButton(
            label: _busy ? 'Signing in...' : 'Sign in',
            onPressed: _busy ? null : _signIn,
          ),
          const SizedBox(height: 22),
          Center(
            child: TextButton(
              onPressed: _busy
                  ? null
                  : () => Navigator.pushNamed(context, AppRoutes.signUp),
              child: const Text('New to WholeMarket? Create account'),
            ),
          ),
        ],
      ),
    ),
  );
}
