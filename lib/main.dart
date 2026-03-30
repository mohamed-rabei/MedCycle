import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'package:shared_preferences/shared_preferences.dart';
import 'core/services/notification_service.dart';
import 'core/localization/app_localizations.dart';
import 'core/providers/locale_provider.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/unified_background.dart';

import 'features/auth/login_screen.dart';
import 'features/auth/onboarding_screen.dart';
import 'features/auth/profile_screen.dart';
import 'features/auth/register_screen.dart';
import 'features/auth/splash_screen.dart';
import 'features/home/home_screen.dart';
import 'features/info/about_screen.dart';
import 'features/info/contact_screen.dart';
import 'features/requests/create_request_screen.dart';
import 'features/requests/requests_screen.dart';
import 'features/rewards/rewards_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Custom error catching for the entire app
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    debugPrint("Flutter Error: ${details.exception}\n${details.stack}");
  };

  try {
    debugPrint("Starting app initialization...");

    // Notification Initialization
    await NotificationService.init();

    // Check if logged in to start polling
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt('userId');
    if (userId != null) {
      NotificationService.startPolling(userId);
    }

    runApp(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => LocaleProvider()),
        ],
        child: const MyApp(),
      ),
    );
    debugPrint("App successfully launched.");
  } catch (e, stack) {
    debugPrint("CRITICAL: Failed to start app: $e\n$stack");
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<LocaleProvider>(
      builder: (context, localeProvider, child) {
        return MaterialApp(
          title: 'MedCycle',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.getTheme(localeProvider.locale),
          // Localization Setup
          locale: localeProvider.locale,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale('ar'), // Arabic
            Locale('en'), // English
          ],
          initialRoute: '/',
          routes: {
            '/': (context) => const SplashScreen(),
            '/onboarding': (context) => const OnboardingScreen(),
            '/login': (context) => const LoginScreen(),
            '/register': (context) => const RegisterScreen(),
            '/home': (context) => const HomeScreen(),
            '/create_request': (context) => const CreateRequestScreen(),
            '/requests': (context) => const RequestsScreen(),
            '/rewards': (context) => const RewardsScreen(),
            '/profile': (context) => const ProfileScreen(),
            '/about': (context) => const AboutScreen(),
            '/contact': (context) => const ContactScreen(),
          },
          builder: (context, child) {
            return UnifiedBackground(child: child!);
          },
        );
      },
    );
  }
}
