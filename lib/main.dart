
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';
import 'core/theme/app_theme.dart';
import 'features/splash/screens/splash_screen.dart';
import 'features/onboarding/screens/onboarding_screen.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/auth/screens/register_screen.dart';
import 'features/home/screens/home_screen.dart';

// Global Navigator Key
final GlobalKey<NavigatorState> navigatorKey =
GlobalKey<NavigatorState>();

// Main Function
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase with platform-specific configuration
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const SmartGardenApp());
}

class SmartGardenApp extends StatelessWidget {
  const SmartGardenApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Listen for Light Mode and Dark Mode changes.
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: AppTheme.themeMode,
      builder: (context, currentMode, child) {
        return MaterialApp(
          navigatorKey: navigatorKey,
          title: 'SMART GARDEN',
          debugShowCheckedModeBanner: false,

          // Application themes
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: currentMode,

          home: SplashScreen(
            onFinished: () {
              navigatorKey.currentState?.pushReplacement(
                MaterialPageRoute(
                  builder: (_) => OnboardingScreen(
                    onFinished: () {
                      navigatorKey.currentState?.pushReplacement(
                        MaterialPageRoute(
                          builder: (_) => const WelcomeScreen(),
                        ),
                      );
                    },
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDarkMode =
        Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.eco_rounded,
                size: 75,
                color: Color(0xFF2E7D32),
              ),

              const SizedBox(height: 20),

              Text(
                'Welcome to SMART GARDEN',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                  color: isDarkMode
                      ? const Color(0xFF81C784)
                      : const Color(0xFF2E7D32),
                ),
              ),

              const SizedBox(height: 25),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => LoginScreen(
                          onLoginSuccess: () {
                            navigatorKey.currentState
                                ?.pushAndRemoveUntil(
                              MaterialPageRoute(
                                builder: (_) => HomeScreen(
                                  onLogout: () {
                                    navigatorKey.currentState
                                        ?.pushAndRemoveUntil(
                                      MaterialPageRoute(
                                        builder: (_) =>
                                        const WelcomeScreen(),
                                      ),
                                          (route) => false,
                                    );
                                  },
                                ),
                              ),
                                  (route) => false,
                            );
                          },

                          onRegister: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => RegisterScreen(
                                  onRegisterSuccess: () {
                                    Navigator.pop(context);

                                    ScaffoldMessenger.of(context)
                                        .showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Registration successful! Please login.',
                                        ),
                                      ),
                                    );
                                  },

                                  onLogin: () {
                                    Navigator.pop(context);
                                  },
                                ),
                              ),
                            );
                          },

                          onForgotPassword: () {
                            ScaffoldMessenger.of(context)
                                .showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Forgot password feature coming soon.',
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    );
                  },
                  child: const Text('Continue to Login'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
