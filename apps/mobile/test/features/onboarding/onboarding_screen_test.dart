import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bloompath/core/app_theme.dart';
import 'package:bloompath/features/onboarding/onboarding_screen.dart';
import 'package:bloompath/providers/auth_provider.dart';
import 'package:bloompath/providers/onboarding_provider.dart';
import 'package:bloompath/providers/theme_provider.dart';
import 'package:bloompath/providers/user_provider.dart';
import 'package:bloompath/services/auth_service.dart';

void main() {
  Future<ProviderContainer> pumpWizard(
    WidgetTester tester, {
    ThemeData? theme,
    SharedPreferences? existingPrefs,
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    late SharedPreferences prefs;
    if (existingPrefs != null) {
      prefs = existingPrefs;
    } else {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
    }

    final authService = MockAuthService(prefs: prefs);
    if (authService.currentUser == null) {
      await authService.signUpWithEmail(
        email: 'sage@example.com',
        password: 'password1',
        displayName: 'Sage',
      );
    }

    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        authServiceProvider.overrideWithValue(authService),
        userProfileRepositoryProvider.overrideWithValue(
          UserProfileRepository(prefs: prefs),
        ),
      ],
    );
    addTearDown(container.dispose);
    await container.read(authStateProvider.future);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: theme ?? AppTheme.light,
          home: const OnboardingScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return container;
  }

  testWidgets(
    'preserves selections cleanly across Back and Next navigation on all 3 steps',
    (tester) async {
      final container = await pumpWizard(tester);

      // Step 1: all 8 interests render, select several.
      expect(find.text('Choose Your Wellness Interests'), findsOneWidget);
      for (final label in const [
        'Sleep',
        'Fitness',
        'Skincare',
        'Haircare',
        'Nutrition',
        'Hydration',
        'Mental Wellness',
        'Ergonomics',
      ]) {
        expect(find.text(label), findsOneWidget);
      }

      await tester.tap(find.byKey(const Key('interest_chip_sleep')));
      await tester.tap(find.byKey(const Key('interest_chip_fitness')));
      await tester.tap(find.byKey(const Key('interest_chip_mental')));
      await tester.pump();
      expect(find.text('3 topics selected for your pathway.'), findsOneWidget);

      await tester.tap(find.byKey(const Key('onboarding_next_button')));
      await tester.pumpAndSettle();

      // Step 2: select Advanced, 45+ min, Gym.
      expect(find.text('Set Your Wellness Goals'), findsOneWidget);
      await tester.ensureVisible(
        find.byKey(const Key('experience_chip_advanced')),
      );
      await tester.tap(find.byKey(const Key('experience_chip_advanced')));
      await tester.ensureVisible(find.byKey(const Key('budget_chip_45')));
      await tester.tap(find.byKey(const Key('budget_chip_45')));
      await tester.ensureVisible(find.byKey(const Key('environment_card_gym')));
      await tester.tap(find.byKey(const Key('environment_card_gym')));
      await tester.pump();

      await tester.tap(find.byKey(const Key('onboarding_next_button')));
      await tester.pumpAndSettle();

      // Step 3: defaults + live summary reflect choices.
      expect(find.text('Your Daily Wellness Reminders'), findsOneWidget);
      expect(find.text('07:30'), findsOneWidget);
      expect(find.text('21:00'), findsOneWidget);
      expect(find.text('Sleep, Fitness, Mental Wellness'), findsOneWidget);
      expect(find.text('Advanced • 45+ min • Gym'), findsOneWidget);

      // Go Back to Step 2 and Step 1 and verify selections are still intact.
      await tester.tap(find.byKey(const Key('onboarding_back_button')));
      await tester.pumpAndSettle();
      expect(find.text('Set Your Wellness Goals'), findsOneWidget);

      await tester.tap(find.byKey(const Key('onboarding_back_button')));
      await tester.pumpAndSettle();
      expect(find.text('Choose Your Wellness Interests'), findsOneWidget);
      expect(find.text('3 topics selected for your pathway.'), findsOneWidget);

      // Return forward to Step 3 and verify goal choices remained preserved.
      await tester.tap(find.byKey(const Key('onboarding_next_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('onboarding_next_button')));
      await tester.pumpAndSettle();
      expect(find.text('Advanced • 45+ min • Gym'), findsOneWidget);

      // Complete onboarding and verify userProfileProvider + onboardingCompleteProvider.
      await tester.tap(find.byKey(const Key('onboarding_complete_button')));
      await tester.pumpAndSettle();

      final profile = container.read(userProfileProvider);
      expect(profile, isNotNull);
      expect(profile!.focusCategories, equals(['sleep', 'fitness', 'mental']));
      expect(profile.experienceLevel, equals('advanced'));
      expect(profile.dailyAvailableMinutes, equals(45));
      expect(profile.environment, equals('gym'));
      expect(profile.preferredReminderTime, equals('07:30'));
      expect(profile.eveningReminderTime, equals('21:00'));
      expect(container.read(onboardingCompleteProvider), isTrue);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('renders cleanly across all 3 steps in dark mode at 390x844', (
    tester,
  ) async {
    await pumpWizard(tester, theme: AppTheme.dark);

    expect(find.text('Step 1 of 3'), findsOneWidget);
    await tester.tap(find.byKey(const Key('onboarding_next_button')));
    await tester.pumpAndSettle();

    expect(find.text('Step 2 of 3'), findsOneWidget);
    await tester.tap(find.byKey(const Key('onboarding_next_button')));
    await tester.pumpAndSettle();

    expect(find.text('Step 3 of 3'), findsOneWidget);
    await tester.tap(find.byKey(const Key('reminders_enabled_switch')));
    await tester.pump();
    expect(find.text('Paused'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
