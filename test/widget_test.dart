import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:wholemarket/providers/auth_provider.dart';

import 'support/fake_auth_service.dart';

import 'package:wholemarket/navigation/app_routes.dart';
import 'package:wholemarket/screens/auth/sign_in_screen.dart';
import 'package:wholemarket/screens/auth/sign_up_screen.dart';
import 'package:wholemarket/screens/auth/forgot_password_screen.dart';

void main() {
  testWidgets('Sign In displays its fields and shows inline errors', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: const SignInScreen(),
        routes: {
          AppRoutes.signUp: (_) => const SignUpScreen(),
          AppRoutes.forgotPassword: (_) => const ForgotPasswordScreen(),
        },
      ),
    );
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
    await tester.ensureVisible(find.text('Sign in'));
    await tester.tap(find.text('Sign in'));
    await tester.pump();
    expect(find.text('Email is required.'), findsOneWidget);
    expect(find.text('Password is required.'), findsOneWidget);
  });

  testWidgets('Create account opens the sign-up screen', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: const SignInScreen(),
        routes: {AppRoutes.signUp: (_) => const SignUpScreen()},
      ),
    );
    await tester.ensureVisible(find.text('New to WholeMarket? Create account'));
    await tester.tap(find.text('New to WholeMarket? Create account'));
    await tester.pumpAndSettle();
    expect(find.text('Create account'), findsWidgets);
    expect(find.text('Start managing your store'), findsOneWidget);
  });

  testWidgets('Invalid credentials show an error on a narrow screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final service = FakeAuthService();
    final auth = AuthProvider(service);
    addTearDown(() async {
      auth.dispose();
      await service.controller.close();
    });
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: auth,
        child: const MaterialApp(home: SignInScreen()),
      ),
    );
    await tester.enterText(find.byType(TextFormField).at(0), 'a@example.com');
    await tester.ensureVisible(find.byType(TextFormField).at(1));
    await tester.enterText(find.byType(TextFormField).at(1), 'wrong-password');
    await tester.ensureVisible(find.text('Sign in'));
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Incorrect email or password.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
