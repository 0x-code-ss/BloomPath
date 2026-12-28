import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bloompath/core/app_router.dart';
import 'package:bloompath/core/app_theme.dart';
import 'package:bloompath/providers/auth_provider.dart';
import 'package:bloompath/providers/onboarding_provider.dart';
import 'package:bloompath/providers/theme_provider.dart';
import 'package:bloompath/services/auth_service.dart';

void main() {
  testWidgets('auth changes redirect between login and onboarding', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final service = MockAuthService(prefs: prefs);
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        authServiceProvider.overrideWithValue(service),
      ],
    );
    addTearDown(container.dispose);

    final router = container.read(appRouterProvider);
    addTearDown(router.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);

    await container
        .read(authControllerProvider.notifier)
        .signUp(email: 'ada@example.com', password: 'secret1');
    await tester.pumpAndSettle();
    expect(find.text('Choose Your Wellness Interests'), findsOneWidget);

    await container.read(authControllerProvider.notifier).signOut();
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'completing onboarding routes to dashboard and survives fresh reload',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final service = MockAuthService(prefs: prefs);
      final firstContainer = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          authServiceProvider.overrideWithValue(service),
        ],
      );
      addTearDown(firstContainer.dispose);

      final firstRouter = firstContainer.read(appRouterProvider);
      addTearDown(firstRouter.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: firstContainer,
          child: MaterialApp.router(
            theme: AppTheme.light,
            routerConfig: firstRouter,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await firstContainer
          .read(authControllerProvider.notifier)
          .signUp(email: 'ada@example.com', password: 'secret1');
      await tester.pumpAndSettle();
      expect(find.text('Choose Your Wellness Interests'), findsOneWidget);

      await tester.tap(find.byKey(const Key('interest_chip_sleep')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('onboarding_next_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('onboarding_next_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('onboarding_complete_button')));
      await tester.pumpAndSettle();

      expect(firstContainer.read(onboardingCompleteProvider), isTrue);
      expect(find.text('Dashboard'), findsWidgets);

      // Simulate browser refresh with a brand-new container and router.
      final reloadedService = MockAuthService(prefs: prefs);
      final reloadedContainer = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          authServiceProvider.overrideWithValue(reloadedService),
        ],
      );
      addTearDown(reloadedContainer.dispose);

      final reloadedRouter = reloadedContainer.read(appRouterProvider);
      addTearDown(reloadedRouter.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: reloadedContainer,
          child: MaterialApp.router(
            theme: AppTheme.light,
            routerConfig: reloadedRouter,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Dashboard'), findsWidgets);
      expect(find.text('Choose Your Wellness Interests'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
