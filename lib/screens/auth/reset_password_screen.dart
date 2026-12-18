import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../widgets/auth_ui.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});
  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _form = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _current.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final error = await context.read<AuthProvider>().updatePassword(
      _current.text,
      _password.text,
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = error;
    });
    if (error == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Password updated.')));
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) => AccountPage(
    title: 'Change password',
    subtitle: 'Confirm your current password and choose a new one',
    child: Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AccountField(
            label: 'CURRENT PASSWORD',
            controller: _current,
            obscureText: true,
            validator: (value) =>
                value == null || value.isEmpty ? 'Password is required.' : null,
          ),
          AccountField(
            label: 'NEW PASSWORD',
            controller: _password,
            obscureText: true,
            validator: AccountValidators.password,
          ),
          AccountField(
            label: 'CONFIRM PASSWORD',
            controller: _confirm,
            obscureText: true,
            validator: (value) =>
                value != _password.text ? 'Passwords do not match.' : null,
          ),
          if (_error != null) AccountError(message: _error!),
          const SizedBox(height: 18),
          AccountPrimaryButton(
            label: _busy ? 'Updating...' : 'Update password',
            onPressed: _busy ? null : _submit,
          ),
        ],
      ),
    ),
  );
}
