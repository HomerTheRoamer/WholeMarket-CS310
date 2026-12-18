import 'package:flutter_test/flutter_test.dart';
import 'package:wholemarket/models/user_profile.dart';
import 'package:wholemarket/providers/auth_provider.dart';

import 'support/fake_auth_service.dart';

void main() {
  test('missing profile fields have safe defaults', () {
    final profile = UserProfile.fromMap('uid', {});
    expect(profile.userId, 'uid');
    expect(profile.ownerName, '');
    expect(profile.storeName, '');
  });

  test(
    'authentication and profile state follow the signed-in account',
    () async {
      final service = FakeAuthService();
      final auth = AuthProvider(service);
      addTearDown(() async {
        auth.dispose();
        await service.controller.close();
      });

      service.controller.add(null);
      await Future<void>.delayed(Duration.zero);
      expect(auth.initializing, isFalse);
      expect(auth.uid, isNull);

      expect(
        await auth.signIn('a@example.com', 'bad'),
        'Incorrect email or password.',
      );
      expect(auth.uid, isNull);

      expect(
        await auth.signUp(
          'a@example.com',
          'correct-password',
          'Owner A',
          'Store A',
        ),
        isNull,
      );
      await Future<void>.delayed(Duration.zero);
      expect(auth.uid, 'a@example.com');
      expect(auth.profile?.storeName, 'Store A');

      expect(await auth.saveProfile('Owner A', 'Updated'), isNull);
      expect(service.profiles['a@example.com']?.storeName, 'Updated');

      expect(await auth.checkVerification(), isNull);
      expect(auth.session?.emailVerified, isTrue);

      expect(await auth.signOut(), isNull);
      expect(auth.uid, isNull);
      expect(auth.profile, isNull);

      expect(await auth.signIn('b@example.com', 'correct-password'), isNull);
      await Future<void>.delayed(Duration.zero);
      expect(auth.uid, 'b@example.com');
      expect(auth.profile, isNull);

      expect(await auth.resetPassword('a@example.com'), isNull);
      expect(service.resetSent, isTrue);
    },
  );
}
