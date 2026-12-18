import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../widgets/auth_ui.dart';

class EmailVerificationScreen extends StatefulWidget {
  const EmailVerificationScreen({super.key});
  @override
  State<EmailVerificationScreen> createState() =>
      _EmailVerificationScreenState();
}

class _EmailVerificationScreenState extends State<EmailVerificationScreen> {
  bool _busy = false;
  String? _error;
  String? _message;

  Future<void> _run(bool send) async {
    if (_busy) return;
    final auth = context.read<AuthProvider>();
    setState(() {
      _busy = true;
      _error = null;
      _message = null;
    });
    final error = send
        ? await auth.sendVerification()
        : await auth.checkVerification();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = error;
      if (error == null) {
        _message = send
            ? 'Verification email sent. Check your inbox.'
            : auth.session?.emailVerified == true
            ? 'Your email is verified.'
            : 'Email not verified yet. Open the link and try again.';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<AuthProvider>().session;
    final verified = session?.emailVerified == true;
    return AccountPage(
      title: 'Email verification',
      subtitle: 'Verify your email address',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Email address: ${session?.email ?? ''}'),
          const SizedBox(height: 18),
          Text(
            verified ? 'Your email is verified.' : 'Send a verification link to your inbox, then return here to check it.',
          ),
          const SizedBox(height: 18),
          if (_error != null) AccountError(message: _error!),
          if (_message != null) Text(_message!),
          if (!verified) ...[
            AccountPrimaryButton(
              label: 'Send verification email',
              onPressed: _busy ? null : () => _run(true),
            ),
            TextButton(
              onPressed: _busy ? null : () => _run(false),
              child: const Text('I have verified my email'),
            ),
          ],
          if (_busy) const Center(child: CircularProgressIndicator()),
        ],
      ),
    );
  }
}
