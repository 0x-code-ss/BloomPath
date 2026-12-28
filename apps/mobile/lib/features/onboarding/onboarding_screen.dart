import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bloompath/core/app_theme.dart';
import 'package:bloompath/core/constants/app_spacing.dart';
import 'package:bloompath/features/onboarding/onboarding_steps.dart';
import 'package:bloompath/providers/onboarding_provider.dart';
import 'package:bloompath/providers/theme_provider.dart';
import 'package:bloompath/providers/user_provider.dart';

typedef OnboardingWizardScreen = OnboardingScreen;

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  static const List<String> _stepNames = <String>[
    'Interests',
    'Goals',
    'Reminders',
  ];

  late final PageController _pageController;
  int _currentPage = 0;
  bool _isSaving = false;

  final Set<String> _selectedInterests = <String>{};
  String _experienceLevel = 'beginner';
  int _dailyMinutes = 20;
  String _environment = 'home_no_equipment';
  TimeOfDay _morningTime = const TimeOfDay(hour: 7, minute: 30);
  TimeOfDay _eveningTime = const TimeOfDay(hour: 21, minute: 0);
  bool _notificationsEnabled = true;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _hydrateFromExistingProfile();
  }

  void _hydrateFromExistingProfile() {
    final existing = ref.read(userProfileProvider);
    if (existing == null) return;

    if (existing.focusCategories.isNotEmpty) {
      _selectedInterests.addAll(existing.focusCategories);
    }
    if (kExperienceLevels.any((c) => c.value == existing.experienceLevel)) {
      _experienceLevel = existing.experienceLevel;
    }
    if (kDailyTimeBudgets.any(
      (c) => c.value == existing.dailyAvailableMinutes,
    )) {
      _dailyMinutes = existing.dailyAvailableMinutes;
    }
    if (existing.environment != null &&
        kEnvironmentOptions.any((c) => c.value == existing.environment)) {
      _environment = existing.environment!;
    }
    _morningTime = parseTime24h(
      existing.preferredReminderTime,
      fallback: const TimeOfDay(hour: 7, minute: 30),
    );
    _eveningTime = parseTime24h(
      existing.eveningReminderTime,
      fallback: const TimeOfDay(hour: 21, minute: 0),
    );
    _notificationsEnabled = existing.notificationsEnabled;
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _toggleInterest(String id) {
    setState(() {
      if (_selectedInterests.contains(id)) {
        _selectedInterests.remove(id);
      } else {
        _selectedInterests.add(id);
      }
    });
  }

  Future<void> _goToPage(int index) async {
    if (index < 0 || index >= _stepNames.length) return;
    await _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _pickTime({required bool isMorning}) async {
    final initial = isMorning ? _morningTime : _eveningTime;
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked == null || !mounted) return;
    setState(() {
      if (isMorning) {
        _morningTime = picked;
      } else {
        _eveningTime = picked;
      }
    });
  }

  Future<void> _completeOnboarding() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);

    try {
      final orderedInterests = kWellnessInterests
          .where((opt) => _selectedInterests.contains(opt.id))
          .map((opt) => opt.id)
          .toList(growable: false);

      await ref
          .read(userProfileProvider.notifier)
          .saveOnboardingPreferences(
            focusCategories: orderedInterests,
            experienceLevel: _experienceLevel,
            dailyAvailableMinutes: _dailyMinutes,
            environment: _environment,
            preferredReminderTime: formatTime24h(_morningTime),
            eveningReminderTime: formatTime24h(_eveningTime),
            notificationsEnabled: _notificationsEnabled,
          );

      await ref.read(onboardingCompleteProvider.notifier).complete();
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  List<String> get _selectedInterestLabels => kWellnessInterests
      .where((opt) => _selectedInterests.contains(opt.id))
      .map((opt) => opt.label)
      .toList(growable: false);

  String get _experienceLabel => kExperienceLevels
      .firstWhere(
        (opt) => opt.value == _experienceLevel,
        orElse: () => kExperienceLevels.first,
      )
      .label;

  String get _dailyMinutesLabel => kDailyTimeBudgets
      .firstWhere(
        (opt) => opt.value == _dailyMinutes,
        orElse: () => kDailyTimeBudgets[1],
      )
      .label;

  String get _environmentLabel => kEnvironmentOptions
      .firstWhere(
        (opt) => opt.value == _environment,
        orElse: () => kEnvironmentOptions.first,
      )
      .label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final bgTop = isDark ? AppTheme.slate : AppTheme.cream;
    final bgBottom = isDark ? const Color(0xFF0B251F) : const Color(0xFFEAF5F0);

    ref.watch(themeModeProvider);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[bgTop, bgBottom],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.sm,
                  AppSpacing.md,
                  AppSpacing.sm,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: scheme.primaryContainer,
                              borderRadius: BorderRadius.circular(
                                AppSpacing.radiusSm,
                              ),
                            ),
                            child: Icon(
                              Icons.spa_rounded,
                              size: 20,
                              color: scheme.primary,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'BloomPath',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          IconButton(
                            key: const Key('onboarding_theme_toggle'),
                            tooltip: isDark
                                ? 'Switch to light mode'
                                : 'Switch to dark mode',
                            onPressed: () {
                              ref
                                  .read(themeModeProvider.notifier)
                                  .toggleTheme(theme.brightness);
                            },
                            icon: Icon(
                              isDark
                                  ? Icons.light_mode_rounded
                                  : Icons.dark_mode_rounded,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Step ${_currentPage + 1} of ${_stepNames.length}',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: scheme.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            _stepNames[_currentPage],
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: List<Widget>.generate(_stepNames.length, (i) {
                          final active = i <= _currentPage;
                          return Expanded(
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              height: 6,
                              margin: EdgeInsets.only(
                                right: i < _stepNames.length - 1 ? 6 : 0,
                              ),
                              decoration: BoxDecoration(
                                color: active
                                    ? scheme.primary
                                    : scheme.outlineVariant,
                                borderRadius: BorderRadius.circular(
                                  AppSpacing.radiusPill,
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: PageView(
                  controller: _pageController,
                  onPageChanged: (index) =>
                      setState(() => _currentPage = index),
                  children: <Widget>[
                    OnboardingInterestsStep(
                      selectedIds: _selectedInterests,
                      onToggle: _toggleInterest,
                    ),
                    OnboardingGoalsStep(
                      experienceLevel: _experienceLevel,
                      dailyMinutes: _dailyMinutes,
                      environment: _environment,
                      onExperienceChanged: (val) =>
                          setState(() => _experienceLevel = val),
                      onMinutesChanged: (val) =>
                          setState(() => _dailyMinutes = val),
                      onEnvironmentChanged: (val) =>
                          setState(() => _environment = val),
                    ),
                    OnboardingRemindersStep(
                      morningTime: _morningTime,
                      eveningTime: _eveningTime,
                      notificationsEnabled: _notificationsEnabled,
                      selectedInterestLabels: _selectedInterestLabels,
                      experienceLabel: _experienceLabel,
                      dailyMinutesLabel: _dailyMinutesLabel,
                      environmentLabel: _environmentLabel,
                      onPickMorning: () => _pickTime(isMorning: true),
                      onPickEvening: () => _pickTime(isMorning: false),
                      onNotificationsChanged: (enabled) =>
                          setState(() => _notificationsEnabled = enabled),
                    ),
                  ],
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: scheme.surface.withValues(alpha: 0.9),
                  border: Border(top: BorderSide(color: scheme.outlineVariant)),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: 12,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 460),
                    child: Row(
                      children: [
                        if (_currentPage > 0) ...[
                          Expanded(
                            child: OutlinedButton(
                              key: const Key('onboarding_back_button'),
                              onPressed: _isSaving
                                  ? null
                                  : () => _goToPage(_currentPage - 1),
                              child: const Text('Back'),
                            ),
                          ),
                          const SizedBox(width: 12),
                        ],
                        Expanded(
                          flex: 2,
                          child: _currentPage < _stepNames.length - 1
                              ? FilledButton(
                                  key: const Key('onboarding_next_button'),
                                  onPressed: () => _goToPage(_currentPage + 1),
                                  child: const Text('Next'),
                                )
                              : FilledButton(
                                  key: const Key('onboarding_complete_button'),
                                  onPressed: _isSaving
                                      ? null
                                      : _completeOnboarding,
                                  child: _isSaving
                                      ? const SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : const Text('Start My Journey'),
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
