import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../navigation/app_routes.dart';
import '../../providers/auth_provider.dart';
import '../../providers/settings_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/auth_ui.dart';

class ProfileSettingsScreen extends StatefulWidget {
  const ProfileSettingsScreen({super.key});

  @override
  State<ProfileSettingsScreen> createState() => _ProfileSettingsScreenState();
}

class _ProfileSettingsScreenState extends State<ProfileSettingsScreen> {
  bool _saving = false;
  bool _changingTheme = false;

  void _feedback(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _editProfile() async {
    final auth = context.read<AuthProvider>();
    final profile = auth.profile;
    final result = await showDialog<List<String>>(
      context: context,
      builder: (_) => _ProfileDialog(
        owner: profile?.ownerName ?? '',
        store: profile?.storeName ?? '',
      ),
    );
    if (!mounted || result == null) return;
    setState(() => _saving = true);
    final error = await auth.saveProfile(result[0], result[1]);
    if (!mounted) return;
    setState(() => _saving = false);
    _feedback(error ?? 'Profile saved.');
  }

  Future<void> _signOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text('Return to the sign-in screen?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    setState(() => _saving = true);
    final error = await context.read<AuthProvider>().signOut();
    if (!mounted) return;
    setState(() => _saving = false);
    if (error != null) _feedback(error);
  }

  Widget _settingsTile(
    IconData icon,
    String title,
    String subtitle,
    VoidCallback? onTap,
  ) => Card(
    margin: const EdgeInsets.only(bottom: 10),
    child: ListTile(
      leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final settings = context.watch<SettingsProvider>();
    final profile = auth.profile;
    final session = auth.session;
    return AccountPage(
      title: 'Profile & settings',
      subtitle: 'Account access and preferences',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.network(
              'https://images.unsplash.com/photo-1542838132-92c53300491e?auto=format&fit=crop&w=760&q=75',
              height: 126,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, error, stackTrace) => Container(
                height: 126,
                color: AppColors.accent,
                alignment: Alignment.center,
                child: const Icon(
                  Icons.storefront,
                  size: 56,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text('PROFILE', style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: 8),
          if (auth.profileLoading)
            const Center(child: CircularProgressIndicator())
          else if (auth.profileError != null) ...[
            AccountError(message: auth.profileError!),
            TextButton(
              onPressed: auth.loadProfile,
              child: const Text('Try again'),
            ),
          ] else if (profile == null)
            const Text('No profile found. Add your store information below.')
          else
            Card(
              child: ListTile(
                leading: const CircleAvatar(child: Icon(Icons.person_outline)),
                title: Text(
                  profile.ownerName.isEmpty ? 'Store owner' : profile.ownerName,
                ),
                subtitle: Text(
                  profile.storeName.isEmpty
                      ? 'No store name'
                      : profile.storeName,
                ),
              ),
            ),
          if (session != null) Text(session.email),
          const SizedBox(height: 20),
          Text(
            'STORE SETTINGS',
            style: Theme.of(context).textTheme.labelMedium,
          ),
          const SizedBox(height: 8),
          _settingsTile(
            Icons.store_outlined,
            'Edit store information',
            profile?.storeName ?? 'Add your details',
            _saving || auth.profileLoading || auth.profileError != null
                ? null
                : _editProfile,
          ),
          const SizedBox(height: 12),
          Text('APPEARANCE', style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: 8),
          Card(
            child: SwitchListTile.adaptive(
              title: const Text('Dark mode'),
              subtitle: const Text('Switch between light and dark themes'),
              secondary: Icon(
                Icons.dark_mode_outlined,
                color: Theme.of(context).colorScheme.primary,
              ),
              value: settings.darkMode,
              onChanged: _changingTheme
                  ? null
                  : (dark) async {
                      setState(() => _changingTheme = true);
                      final saved = await settings.setDarkMode(dark);
                      if (!mounted) return;
                      setState(() => _changingTheme = false);
                      _feedback(
                        saved
                            ? 'Theme saved.'
                            : 'Could not save theme preference.',
                      );
                    },
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'ACCOUNT SECURITY',
            style: Theme.of(context).textTheme.labelMedium,
          ),
          const SizedBox(height: 8),
          _settingsTile(
            Icons.email_outlined,
            'Email verification',
            session?.emailVerified == true ? 'Verified' : 'Not verified',
            _saving
                ? null
                : () => Navigator.pushNamed(context, AppRoutes.verifyEmail),
          ),
          _settingsTile(
            Icons.lock_outline,
            'Change password',
            'Update your account password',
            _saving
                ? null
                : () => Navigator.pushNamed(context, AppRoutes.resetPassword),
          ),
          if (_saving) const Center(child: CircularProgressIndicator()),
          const SizedBox(height: 12),
          TextButton.icon(
            onPressed: _saving ? null : _signOut,
            icon: const Icon(Icons.logout),
            label: const Text('Sign out'),
          ),
        ],
      ),
    );
  }
}

class _ProfileDialog extends StatefulWidget {
  const _ProfileDialog({required this.owner, required this.store});
  final String owner;
  final String store;

  @override
  State<_ProfileDialog> createState() => _ProfileDialogState();
}

class _ProfileDialogState extends State<_ProfileDialog> {
  final _form = GlobalKey<FormState>();
  late final _owner = TextEditingController(text: widget.owner);
  late final _store = TextEditingController(text: widget.store);

  @override
  void dispose() {
    _owner.dispose();
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Edit store information'),
    content: Form(
      key: _form,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AccountField(
              label: 'FULL NAME',
              controller: _owner,
              validator: AccountValidators.profileName,
            ),
            AccountField(
              label: 'STORE NAME',
              controller: _store,
              validator: AccountValidators.profileName,
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () {
          if (_form.currentState!.validate()) {
            Navigator.pop(context, [_owner.text.trim(), _store.text.trim()]);
          }
        },
        child: const Text('Save'),
      ),
    ],
  );
}
