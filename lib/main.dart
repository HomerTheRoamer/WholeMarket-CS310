import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'navigation/app_routes.dart';
import 'providers/auth_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/product_provider.dart';
import 'providers/promotion_provider.dart';
import 'providers/competitor_provider.dart';
import 'services/auth_service.dart';
import 'services/settings_service.dart';
import 'screens/auth/sign_in_screen.dart';
import 'screens/auth/sign_up_screen.dart';
import 'screens/auth/forgot_password_screen.dart';
import 'screens/auth/email_verification_screen.dart';
import 'screens/auth/reset_password_screen.dart';
import 'screens/account/profile_settings_screen.dart';
import 'screens/dashboard/dashboard_screen.dart';
import 'screens/inventory/inventory_screen.dart';
import 'screens/pricing/competitor_comparison_screen.dart';
import 'screens/pricing/discount_recommendations_screen.dart';
import 'screens/promotions/promotion_planner_screen.dart';
import 'theme/app_theme.dart';
import 'theme/app_colors.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (_) {
    runApp(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Could not initialize Firebase. Check the project configuration '
                'and restart WholeMarket.',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ),
    );
    return;
  }

  final settings = SettingsProvider(SettingsService());
  await settings.load();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => settings),
        ChangeNotifierProvider(
          create: (_) => AuthProvider(FirebaseAuthService()),
        ),
      ],
      child: const WholeMarketApp(),
    ),
  );
}

class WholeMarketApp extends StatelessWidget {
  const WholeMarketApp({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (auth.initializing) {
      return const MaterialApp(
        home: Scaffold(body: Center(child: CircularProgressIndicator())),
      );
    }
    if (auth.sessionError != null) {
      return MaterialApp(
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(auth.sessionError!, textAlign: TextAlign.center),
            ),
          ),
        ),
      );
    }

    final uid = auth.uid;
    if (uid == null)
      return const _SessionApp(key: ValueKey('guest'), signedIn: false);

    // The session key also discards the old navigator and all its protected routes.
    // Each data provider is created with an immutable authenticated UID.
    return MultiProvider(
      key: ValueKey(uid),
      providers: [
        ChangeNotifierProvider(
          create: (_) => ProductProvider(uid)..loadProducts(),
        ),
        ChangeNotifierProvider(
          create: (_) => PromotionProvider(uid)..loadPromotions(),
        ),
        ChangeNotifierProvider(
          create: (_) => CompetitorProvider(uid)..loadObservations(),
        ),
      ],
      child: const _SessionApp(signedIn: true),
    );
  }
}

class _SessionApp extends StatelessWidget {
  const _SessionApp({super.key, required this.signedIn});
  final bool signedIn;

  @override
  Widget build(BuildContext context) {
    final light = AppTheme.lightTheme;
    final dark = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.dark,
      ),
    );
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'WholeMarket',
      theme: light.copyWith(
        textTheme: GoogleFonts.interTextTheme(light.textTheme),
      ),
      darkTheme: dark.copyWith(
        textTheme: GoogleFonts.interTextTheme(dark.textTheme),
      ),
      themeMode: context.watch<SettingsProvider>().themeMode,
      home: signedIn ? const HomeScreen() : const SignInScreen(),
      routes: signedIn
          ? {
              AppRoutes.home: (_) => const HomeScreen(),
              AppRoutes.profile: (_) => const ProfileSettingsScreen(),
              AppRoutes.verifyEmail: (_) => const EmailVerificationScreen(),
              AppRoutes.resetPassword: (_) => const ResetPasswordScreen(),
            }
          : {
              AppRoutes.signIn: (_) => const SignInScreen(),
              AppRoutes.signUp: (_) => const SignUpScreen(),
              AppRoutes.forgotPassword: (_) => const ForgotPasswordScreen(),
            },
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedIndex = 0;
  bool showActiveOffers = false;
  int? initialInventoryFilter;

  void _changeTab(int index) {
    setState(() {
      selectedIndex = index;
      if (index != 1) initialInventoryFilter = null;
      if (index != 3) showActiveOffers = false;
    });
  }

  void _openExpiringSoon() {
    setState(() {
      initialInventoryFilter = 1;
      selectedIndex = 1;
    });
  }

  void _openActiveOffers() {
    setState(() {
      showActiveOffers = true;
      selectedIndex = 3;
    });
  }

  void _openPriceGaps() {
    Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => const CompetitorComparisonScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: selectedIndex,
        children: [
          DashboardScreen(
            onAddProduct: () => _changeTab(1),
            onViewPricing: () => _changeTab(2),
            onExpiringSoon: _openExpiringSoon,
            onActiveOffers: _openActiveOffers,
            onPriceGaps: _openPriceGaps,
            onSuggestions: () => _changeTab(2),
            onProfile: () => Navigator.pushNamed(context, AppRoutes.profile),
          ),
          InventoryScreen(initialExpiryFilter: initialInventoryFilter),
          const DiscountRecommendationsScreen(),
          PromotionPlannerScreen(initialShowActiveOnly: showActiveOffers),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: _changeTab,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2),
            label: 'Inventory',
          ),
          NavigationDestination(
            icon: Icon(Icons.sell_outlined),
            selectedIcon: Icon(Icons.sell),
            label: 'Pricing',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month),
            label: 'Promos',
          ),
        ],
      ),
    );
  }
}
