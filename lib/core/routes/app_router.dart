import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/screens/splash_screen.dart';
import '../../features/auth/screens/onboarding_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/signup_screen.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/mood/screens/mood_selector_screen.dart';
import '../../features/media_picker/screens/media_picker_screen.dart';
import '../../features/customize/screens/customize_screen.dart';
import '../../features/generation/screens/generation_screen.dart';
import '../../features/player/screens/reel_player_screen.dart';
import '../../features/my_reels/screens/my_reels_screen.dart';
import '../../features/settings/screens/settings_screen.dart';
import '../../shared/models/reel_job.dart';

class AppRoutes {
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String home = '/home';
  static const String moodSelector = '/mood';
  static const String mediaPicker = '/media-picker';
  static const String customize = '/customize';
  static const String generation = '/generation';
  static const String reelPlayer = '/player';
  static const String myReels = '/my-reels';
  static const String settings = '/settings';
}

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: false,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.signup,
        builder: (context, state) => const SignupScreen(),
      ),
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.moodSelector,
        builder: (context, state) => const MoodSelectorScreen(),
      ),
      GoRoute(
        path: AppRoutes.mediaPicker,
        builder: (context, state) {
          final mood = state.extra as String? ?? 'memories';
          return MediaPickerScreen(selectedMood: mood);
        },
      ),
      GoRoute(
        path: AppRoutes.customize,
        builder: (context, state) {
          final args = state.extra as Map<String, dynamic>? ?? {};
          return CustomizeScreen(
            mood: args['mood'] as String? ?? 'memories',
            mediaIds: (args['mediaIds'] as List?)?.cast<String>() ?? [],
          );
        },
      ),
      GoRoute(
        path: AppRoutes.generation,
        builder: (context, state) {
          final job = state.extra as ReelJob;
          return GenerationScreen(job: job);
        },
      ),
      GoRoute(
        path: AppRoutes.reelPlayer,
        builder: (context, state) {
          final args = state.extra as Map<String, dynamic>? ?? {};
          return ReelPlayerScreen(
            reelUrl: args['reelUrl'] as String? ?? '',
            reelTitle: args['reelTitle'] as String? ?? 'My Reel',
          );
        },
      ),
      GoRoute(
        path: AppRoutes.myReels,
        builder: (context, state) => const MyReelsScreen(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      backgroundColor: const Color(0xFF0A0A0F),
      body: Center(
        child: Text(
          'Page not found',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ),
    ),
  );
});
