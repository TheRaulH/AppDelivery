// ignore_for_file: avoid_print

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Key para almacenar el estado del onboarding en SharedPreferences
const String _onboardingKey = 'onboarding_completed';

// Notifier para manejar el estado persistente del onboarding
class OnboardingNotifier extends StateNotifier<bool> {
  OnboardingNotifier() : super(false) {
    _loadOnboardingStatus();
  }

  Future<void> _loadOnboardingStatus() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      state = prefs.getBool(_onboardingKey) ?? false;
      print('📱 Onboarding status loaded: $state'); // Debug
    } catch (e) {
      print('❌ Error loading onboarding status: $e');
      state = false;
    }
  }

  Future<void> completeOnboarding() async {
    try {
      print('📱 Starting to complete onboarding...');
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_onboardingKey, true);
      state = true;
      print(
        '✅ Onboarding completed and saved. Value: ${prefs.getBool(_onboardingKey)}',
      );
    } catch (e) {
      print('❌ Error completing onboarding: $e');
      state = true;
    }
  }
}

// Provider que expone el estado del onboarding y el notifier para actualizarlo
final onboardingCompletedProvider =
    StateNotifierProvider<OnboardingNotifier, bool>(
      (ref) => OnboardingNotifier(),
    );

// Opcional: un proveedor solo para leer si está completado
final didOnboardingCompleteProvider = Provider<bool>((ref) {
  return ref.watch(onboardingCompletedProvider);
});
