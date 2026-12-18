import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';

import '../../widgets/auth_ui.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});
  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _store = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _store.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _signUp() async {
    if (!_form.currentState!.validate() || _saving) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final error = await context.read<AuthProvider>().signUp(
      _email.text.trim(),
      _password.text,
      _name.text.trim(),
      _store.text.trim(),
    );
    if (mounted)
      setState(() {
        _saving = false;
        _error = error;
      });
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_saving,
    child: AccountPage(
      title: 'Create account',
      subtitle: 'Start managing your store',
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_error != null) AccountError(message: _error!),
            AccountField(
              label: 'FULL NAME',
              hint: 'Enter your name',
              controller: _name,
              textInputAction: TextInputAction.next,
              validator: AccountValidators.profileName,
              maxLength: 120,
            ),
            AccountField(
              label: 'STORE NAME',
              hint: 'Enter shop name',
              controller: _store,
              textInputAction: TextInputAction.next,
              validator: AccountValidators.profileName,
              maxLength: 120,
            ),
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
              hint: 'Create password',
              controller: _password,
              obscureText: true,
              textInputAction: TextInputAction.done,
              validator: AccountValidators.password,
            ),
            const SizedBox(height: 12),
            AccountPrimaryButton(
              label: _saving ? 'Creating account...' : 'Create account',
              onPressed: _saving ? null : _signUp,
            ),
            const SizedBox(height: 18),
            Center(
              child: TextButton(
                onPressed: _saving ? null : () => Navigator.pop(context),
                child: const Text('Already have an account? Sign in'),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
