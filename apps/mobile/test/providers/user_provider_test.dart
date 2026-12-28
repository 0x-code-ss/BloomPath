import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bloompath/models/user_profile.dart';
import 'package:bloompath/providers/auth_provider.dart';
import 'package:bloompath/providers/theme_provider.dart';
import 'package:bloompath/providers/user_provider.dart';
import 'package:bloompath/services/auth_service.dart';

void main() {
  group('UserProfile model & userProfileProvider', () {
    test('supports optional environment & eveningReminderTime safely', () {
      const legacy = UserProfile(id: 'u-1');
      expect(legacy.environment, isNull);
      expect(legacy.eveningReminderTime, isNull);
      expect(legacy.toJson().containsKey('environment'), isFalse);
      expect(legacy.toJson().containsKey('eveningReminderTime'), isFalse);

      final parsed = UserProfile.fromJson(<String, dynamic>{
        'uid': 'u-2',
        'focusCategories': const <String>['sleep', 'hydration'],
        'experienceLevel': 'intermediate',
        'dailyAvailableMinutes': 30,
        'setup': 'home_basic_gear',
        'preferredReminderTime': '07:30',
        'eveningReminderTime': '21:15',
      });
      expect(parsed.environment, equals('home_basic_gear'));
      expect(parsed.preferredReminderTime, equals('07:30'));
      expect(parsed.eveningReminderTime, equals('21:15'));
      expect(UserProfile.fromJson(parsed.toJson()), equals(parsed));

      final cleared = parsed.copyWith(
        clearEnvironment: true,
        clearEveningReminderTime: true,
      );
      expect(cleared.environment, isNull);
      expect(cleared.eveningReminderTime, isNull);
    });

    test(
      'persists onboarding preferences locally and restores after reload',
      () async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final authService = MockAuthService(prefs: prefs);
        await authService.signUpWithEmail(
          email: 'kai@example.com',
          password: 'password1',
          displayName: 'Kai',
        );

        UserProfile? syncedProfile;
        final firstContainer = ProviderContainer(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            authServiceProvider.overrideWithValue(authService),
            userProfileRepositoryProvider.overrideWithValue(
              UserProfileRepository(
                prefs: prefs,
                remoteSync: (profile) async {
                  syncedProfile = profile;
                },
              ),
            ),
          ],
        );
        addTearDown(firstContainer.dispose);

        // Ensure auth stream has delivered the signed-in user.
        await firstContainer.read(authStateProvider.future);

        final saved = await firstContainer
            .read(userProfileProvider.notifier)
            .saveOnboardingPreferences(
              focusCategories: const <String>['sleep', 'fitness', 'mental'],
              experienceLevel: 'intermediate',
              dailyAvailableMinutes: 30,
              environment: 'home_basic_gear',
              preferredReminderTime: '07:30',
              eveningReminderTime: '21:00',
            );

        expect(saved.id, equals('mock-kai@example.com'));
        expect(saved.displayName, equals('Kai'));
        expect(saved.focusCategories, equals(['sleep', 'fitness', 'mental']));
        expect(saved.experienceLevel, equals('intermediate'));
        expect(saved.dailyAvailableMinutes, equals(30));
        expect(saved.environment, equals('home_basic_gear'));
        expect(saved.preferredReminderTime, equals('07:30'));
        expect(saved.eveningReminderTime, equals('21:00'));
        expect(syncedProfile, equals(saved));

        // Recreate container with same prefs to simulate app reload.
        final reloadedAuth = MockAuthService(prefs: prefs);
        final reloadedContainer = ProviderContainer(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            authServiceProvider.overrideWithValue(reloadedAuth),
            userProfileRepositoryProvider.overrideWithValue(
              UserProfileRepository(prefs: prefs),
            ),
          ],
        );
        addTearDown(reloadedContainer.dispose);

        await reloadedContainer.read(authStateProvider.future);
        final restored = reloadedContainer.read(userProfileProvider);
        expect(restored, isNotNull);
        expect(
          restored!.focusCategories,
          equals(['sleep', 'fitness', 'mental']),
        );
        expect(restored.experienceLevel, equals('intermediate'));
        expect(restored.dailyAvailableMinutes, equals(30));
        expect(restored.environment, equals('home_basic_gear'));
        expect(restored.preferredReminderTime, equals('07:30'));
        expect(restored.eveningReminderTime, equals('21:00'));
      },
    );

    test(
      'continues saving locally when optional Firestore sync fails',
      () async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final repo = UserProfileRepository(
          prefs: prefs,
          remoteSync: (_) async => throw StateError('offline'),
        );

        const profile = UserProfile(
          id: 'local-only',
          focusCategories: <String>['hydration'],
          experienceLevel: 'beginner',
          dailyAvailableMinutes: 10,
          environment: 'home_no_equipment',
          preferredReminderTime: '08:00',
          eveningReminderTime: '20:30',
        );

        await repo.save(profile);
        final readBack = repo.readLocal('local-only');
        expect(readBack, equals(profile));
      },
    );
  });
}
