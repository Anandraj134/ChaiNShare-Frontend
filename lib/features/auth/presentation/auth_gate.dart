import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../home/presentation/home_screen.dart';
import '../../splash/presentation/splash_screen.dart';
import 'login_screen.dart';
import '../application/auth_controller.dart';
import '../application/auth_state.dart';

class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);

    if (authState.isLoading) {
      return const SplashScreen();
    }

    if (authState.status == AuthStatus.authenticated) {
      return const HomeScreen();
    }

    return const LoginScreen();
  }
}
