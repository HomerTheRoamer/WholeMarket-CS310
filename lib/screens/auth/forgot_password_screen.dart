import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../widgets/auth_ui.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});
  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  bool _busy = false;
  String? _error;
  bool _sent = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
      _sent = false;
    });
    final error = await context.read<AuthProvider>().resetPassword(
      _email.text.trim(),
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = error;
      _sent = error == null;
    });
  }

  @override
  Widget build(BuildContext context) => AccountPage(
    title: 'Forgot password',
    subtitle: 'Recover access to your WholeMarket account',
    child: Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Enter your registered email address.'),
          const SizedBox(height: 20),
          AccountField(
            label: 'EMAIL ADDRESS',
            hint: 'Enter registered email',
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            validator: AccountValidators.email,
          ),
          if (_error != null) AccountError(message: _error!),
          if (_sent)
            const Padding(
              padding: EdgeInsets.only(bottom: 16),
              child: Text(
                'If the account exists, check your inbox for a password reset link.',
              ),
            ),
          AccountPrimaryButton(
            label: _busy ? 'Sending...' : 'Send reset link',
            onPressed: _busy ? null : _send,
          ),
          const SizedBox(height: 18),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Back to sign in'),
          ),
        ],
      ),
    ),
  );
}
