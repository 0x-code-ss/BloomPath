import 'package:flutter/material.dart';

import 'package:bloompath/core/constants/app_colors.dart';
import 'package:bloompath/core/constants/app_spacing.dart';

class WellnessInterestOption {
  const WellnessInterestOption({
    required this.id,
    required this.label,
    required this.icon,
  });

  final String id;
  final String label;
  final IconData icon;
}

class OnboardingChoice<T> {
  const OnboardingChoice({
    required this.value,
    required this.label,
    this.subtitle,
    this.icon,
  });

  final T value;
  final String label;
  final String? subtitle;
  final IconData? icon;
}

const List<WellnessInterestOption> kWellnessInterests =
    <WellnessInterestOption>[
      WellnessInterestOption(
        id: 'sleep',
        label: 'Sleep',
        icon: Icons.bedtime_outlined,
      ),
      WellnessInterestOption(
        id: 'fitness',
        label: 'Fitness',
        icon: Icons.fitness_center_rounded,
      ),
      WellnessInterestOption(
        id: 'skincare',
        label: 'Skincare',
        icon: Icons.face_retouching_natural_outlined,
      ),
      WellnessInterestOption(
        id: 'haircare',
        label: 'Haircare',
        icon: Icons.auto_awesome_outlined,
      ),
      WellnessInterestOption(
        id: 'nutrition',
        label: 'Nutrition',
        icon: Icons.restaurant_outlined,
      ),
      WellnessInterestOption(
        id: 'hydration',
        label: 'Hydration',
        icon: Icons.water_drop_outlined,
      ),
      WellnessInterestOption(
        id: 'mental',
        label: 'Mental Wellness',
        icon: Icons.self_improvement_rounded,
      ),
      WellnessInterestOption(
        id: 'ergonomics',
        label: 'Ergonomics',
        icon: Icons.chair_alt_outlined,
      ),
    ];

const List<OnboardingChoice<String>> kExperienceLevels =
    <OnboardingChoice<String>>[
      OnboardingChoice<String>(value: 'beginner', label: 'Beginner'),
      OnboardingChoice<String>(value: 'intermediate', label: 'Intermediate'),
      OnboardingChoice<String>(value: 'advanced', label: 'Advanced'),
    ];

const List<OnboardingChoice<int>> kDailyTimeBudgets = <OnboardingChoice<int>>[
  OnboardingChoice<int>(value: 10, label: '10 min'),
  OnboardingChoice<int>(value: 20, label: '20 min'),
  OnboardingChoice<int>(value: 30, label: '30 min'),
  OnboardingChoice<int>(value: 45, label: '45+ min'),
];

const List<OnboardingChoice<String>> kEnvironmentOptions =
    <OnboardingChoice<String>>[
      OnboardingChoice<String>(
        value: 'home_no_equipment',
        label: 'Home - No Equipment',
        subtitle: 'Bodyweight, stretching, and mindful routines anywhere',
        icon: Icons.home_outlined,
      ),
      OnboardingChoice<String>(
        value: 'home_basic_gear',
        label: 'Home - Basic Gear',
        subtitle: 'Mat, light bands, kettlebell, or skincare essentials',
        icon: Icons.weekend_outlined,
      ),
      OnboardingChoice<String>(
        value: 'gym',
        label: 'Gym',
        subtitle: 'Full weights, cardio machines, and studio spaces',
        icon: Icons.fitness_center_rounded,
      ),
    ];

String formatTime24h(TimeOfDay time) {
  final hh = time.hour.toString().padLeft(2, '0');
  final mm = time.minute.toString().padLeft(2, '0');
  return '$hh:$mm';
}

TimeOfDay parseTime24h(String? raw, {required TimeOfDay fallback}) {
  if (raw == null || raw.isEmpty) return fallback;
  final parts = raw.split(':');
  if (parts.length != 2) return fallback;
  final hour = int.tryParse(parts[0]);
  final minute = int.tryParse(parts[1]);
  if (hour == null ||
      minute == null ||
      hour < 0 ||
      hour > 23 ||
      minute < 0 ||
      minute > 59) {
    return fallback;
  }
  return TimeOfDay(hour: hour, minute: minute);
}

class OnboardingInterestsStep extends StatelessWidget {
  const OnboardingInterestsStep({
    super.key,
    required this.selectedIds,
    required this.onToggle,
  });

  final Set<String> selectedIds;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return _StepScrollWrapper(
      eyebrow: 'Personalize your gift',
      eyebrowIcon: Icons.card_giftcard_rounded,
      title: 'Choose Your Wellness Interests',
      subtitle:
          'Select the habits you want to nurture this season. You can pick several.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: kWellnessInterests.map((option) {
              final selected = selectedIds.contains(option.id);
              return _SelectablePill(
                key: Key('interest_chip_${option.id}'),
                label: option.label,
                icon: option.icon,
                selected: selected,
                onTap: () => onToggle(option.id),
              );
            }).toList(),
          ),
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: 12,
            ),
            decoration: BoxDecoration(
              color: scheme.surfaceContainer,
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: Row(
              children: [
                Icon(
                  selectedIds.isEmpty
                      ? Icons.touch_app_outlined
                      : Icons.check_circle_outline_rounded,
                  size: 18,
                  color: scheme.primary,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    selectedIds.isEmpty
                        ? 'Tap any topics above to tailor your daily plan.'
                        : '${selectedIds.length} topic${selectedIds.length == 1 ? '' : 's'} selected for your pathway.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class OnboardingGoalsStep extends StatelessWidget {
  const OnboardingGoalsStep({
    super.key,
    required this.experienceLevel,
    required this.dailyMinutes,
    required this.environment,
    required this.onExperienceChanged,
    required this.onMinutesChanged,
    required this.onEnvironmentChanged,
  });

  final String experienceLevel;
  final int dailyMinutes;
  final String environment;
  final ValueChanged<String> onExperienceChanged;
  final ValueChanged<int> onMinutesChanged;
  final ValueChanged<String> onEnvironmentChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return _StepScrollWrapper(
      eyebrow: 'Pace & Space',
      eyebrowIcon: Icons.auto_awesome_rounded,
      title: 'Set Your Wellness Goals',
      subtitle:
          'Match your experience, daily time budget, and where you practice.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Experience level', style: theme.textTheme.titleSmall),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: kExperienceLevels.map((choice) {
              return _SelectablePill(
                key: Key('experience_chip_${choice.value}'),
                label: choice.label,
                selected: experienceLevel == choice.value,
                onTap: () => onExperienceChanged(choice.value),
              );
            }).toList(),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text('Daily time budget', style: theme.textTheme.titleSmall),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: kDailyTimeBudgets.map((choice) {
              return _SelectablePill(
                key: Key('budget_chip_${choice.value}'),
                label: choice.label,
                icon: Icons.schedule_rounded,
                selected: dailyMinutes == choice.value,
                onTap: () => onMinutesChanged(choice.value),
              );
            }).toList(),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text('Environment', style: theme.textTheme.titleSmall),
          const SizedBox(height: AppSpacing.sm),
          Column(
            children: kEnvironmentOptions.map((choice) {
              final selected = environment == choice.value;
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: _EnvironmentOptionCard(
                  key: Key('environment_card_${choice.value}'),
                  option: choice,
                  selected: selected,
                  onTap: () => onEnvironmentChanged(choice.value),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class OnboardingRemindersStep extends StatelessWidget {
  const OnboardingRemindersStep({
    super.key,
    required this.morningTime,
    required this.eveningTime,
    required this.notificationsEnabled,
    required this.selectedInterestLabels,
    required this.experienceLabel,
    required this.dailyMinutesLabel,
    required this.environmentLabel,
    required this.onPickMorning,
    required this.onPickEvening,
    required this.onNotificationsChanged,
  });

  final TimeOfDay morningTime;
  final TimeOfDay eveningTime;
  final bool notificationsEnabled;
  final List<String> selectedInterestLabels;
  final String experienceLabel;
  final String dailyMinutesLabel;
  final String environmentLabel;
  final VoidCallback onPickMorning;
  final VoidCallback onPickEvening;
  final ValueChanged<bool> onNotificationsChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final morningText = formatTime24h(morningTime);
    final eveningText = formatTime24h(eveningTime);

    return _StepScrollWrapper(
      eyebrow: 'Gentle Rhythm',
      eyebrowIcon: Icons.notifications_active_outlined,
      title: 'Your Daily Wellness Reminders',
      subtitle:
          'Pick morning and evening check-in times to keep your streak steady.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _ReminderTimeCard(
                  key: const Key('morning_reminder_card'),
                  label: 'Morning',
                  timeText: morningText,
                  icon: Icons.wb_sunny_outlined,
                  enabled: notificationsEnabled,
                  onTap: onPickMorning,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ReminderTimeCard(
                  key: const Key('evening_reminder_card'),
                  label: 'Evening',
                  timeText: eveningText,
                  icon: Icons.nights_stay_outlined,
                  enabled: notificationsEnabled,
                  onTap: onPickEvening,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Card(
            child: SwitchListTile.adaptive(
              key: const Key('reminders_enabled_switch'),
              value: notificationsEnabled,
              onChanged: onNotificationsChanged,
              title: Text(
                'Enable daily wellness reminders',
                style: theme.textTheme.titleSmall,
              ),
              subtitle: Text(
                notificationsEnabled
                    ? 'Gentle nudges at $morningText and $eveningText'
                    : 'Reminders paused — you can turn them on later',
                style: theme.textTheme.bodySmall,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Container(
            width: double.infinity,
            padding: AppSpacing.cardPadding,
            decoration: BoxDecoration(
              color: scheme.primaryContainer.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
              border: Border.all(color: scheme.primary.withValues(alpha: 0.25)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.spa_rounded, size: 18, color: scheme.primary),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        'Your Season Plan Summary',
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: scheme.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _SummaryRow(
                  label: 'Interests',
                  value: selectedInterestLabels.isEmpty
                      ? 'General Wellness'
                      : selectedInterestLabels.join(', '),
                ),
                const SizedBox(height: 6),
                _SummaryRow(
                  label: 'Goals',
                  value:
                      '$experienceLabel • $dailyMinutesLabel • $environmentLabel',
                ),
                const SizedBox(height: 6),
                _SummaryRow(
                  label: 'Reminders',
                  value: notificationsEnabled
                      ? '$morningText & $eveningText'
                      : 'Paused',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StepScrollWrapper extends StatelessWidget {
  const _StepScrollWrapper({
    required this.eyebrow,
    required this.eyebrowIcon,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String eyebrow;
  final IconData eyebrowIcon;
  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final festiveAccent = isDark ? AppColors.warningDark : AppColors.warning;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.lg,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: festiveAccent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(eyebrowIcon, size: 15, color: festiveAccent),
                    const SizedBox(width: 6),
                    Text(
                      eyebrow,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: festiveAccent,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text(title, style: theme.textTheme.headlineSmall),
              const SizedBox(height: 6),
              Text(
                subtitle,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

class _SelectablePill extends StatelessWidget {
  const _SelectablePill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Material(
      color: selected ? scheme.primaryContainer : scheme.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
            border: Border.all(
              color: selected ? scheme.primary : scheme.outlineVariant,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 17,
                  color: selected
                      ? scheme.onPrimaryContainer
                      : scheme.onSurfaceVariant,
                ),
                const SizedBox(width: 7),
              ],
              Text(
                label,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontSize: 13.5,
                  color: selected
                      ? scheme.onPrimaryContainer
                      : scheme.onSurface,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
              if (selected) ...[
                const SizedBox(width: 6),
                Icon(
                  Icons.check_rounded,
                  size: 16,
                  color: scheme.onPrimaryContainer,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _EnvironmentOptionCard extends StatelessWidget {
  const _EnvironmentOptionCard({
    super.key,
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final OnboardingChoice<String> option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Material(
      color: selected ? scheme.primaryContainer : scheme.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
            border: Border.all(
              color: selected ? scheme.primary : scheme.outlineVariant,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: selected
                      ? scheme.primary.withValues(alpha: 0.14)
                      : scheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
                child: Icon(
                  option.icon ?? Icons.place_outlined,
                  size: 20,
                  color: selected ? scheme.primary : scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      option.label,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: selected
                            ? scheme.onPrimaryContainer
                            : scheme.onSurface,
                      ),
                    ),
                    if (option.subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        option.subtitle!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: selected
                              ? scheme.onPrimaryContainer.withValues(
                                  alpha: 0.85,
                                )
                              : scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Icon(
                selected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_off_rounded,
                size: 20,
                color: selected ? scheme.primary : scheme.outline,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReminderTimeCard extends StatelessWidget {
  const _ReminderTimeCard({
    super.key,
    required this.label,
    required this.timeText,
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final String timeText;
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Opacity(
      opacity: enabled ? 1.0 : 0.55,
      child: Material(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
          child: Container(
            padding: AppSpacing.cardPadding,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(icon, size: 18, color: scheme.primary),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        label,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  timeText,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: scheme.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Tap to change',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 78,
          child: Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
