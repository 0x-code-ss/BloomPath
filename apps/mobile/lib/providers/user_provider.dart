import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bloompath/models/user_profile.dart';
import 'package:bloompath/providers/auth_provider.dart';
import 'package:bloompath/providers/theme_provider.dart';

const bool _useMockMode = bool.fromEnvironment(
  'USE_MOCK_AI',
  defaultValue: false,
);

typedef RemoteProfileSync = Future<void> Function(UserProfile profile);

/// Persists [UserProfile] locally via [SharedPreferences] and optionally syncs
/// onboarding preferences to Cloud Firestore `users/{uid}`.
class UserProfileRepository {
  const UserProfileRepository({this.prefs, this.remoteSync});

  static const String storageKeyPrefix = 'bloompath_user_profile';

  final SharedPreferences? prefs;
  final RemoteProfileSync? remoteSync;

  static String storageKeyFor(String? uid) {
    final trimmed = uid?.trim() ?? '';
    return trimmed.isEmpty
        ? '${storageKeyPrefix}_default'
        : '${storageKeyPrefix}_$trimmed';
  }

  UserProfile? readLocal(String? uid) {
    final store = prefs;
    if (store == null) return null;

    final raw =
        store.getString(storageKeyFor(uid)) ??
        (uid != null && uid.isNotEmpty
            ? store.getString(storageKeyFor(null))
            : null);
    if (raw == null || raw.isEmpty) return null;

    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return UserProfile.fromJson(decoded);
      }
      if (decoded is Map) {
        return UserProfile.fromJson(Map<String, dynamic>.from(decoded));
      }
    } catch (_) {
      // Ignore malformed stored profile JSON and treat as unset.
    }
    return null;
  }

  Future<void> save(UserProfile profile) async {
    final store = prefs ?? await _tryGetPrefs();
    if (store != null) {
      await store.setString(
        storageKeyFor(profile.id),
        jsonEncode(profile.toJson()),
      );
    }

    if (remoteSync != null) {
      try {
        await remoteSync!(profile);
      } catch (error) {
        debugPrint('BloomPath: Skipping Firestore profile sync ($error).');
      }
    }
  }

  Future<SharedPreferences?> _tryGetPrefs() async {
    try {
      return await SharedPreferences.getInstance();
    } catch (_) {
      return null;
    }
  }
}

Future<void> _syncProfileToFirestore(UserProfile profile) async {
  if (_useMockMode || Firebase.apps.isEmpty) return;

  final firebaseUser = FirebaseAuth.instance.currentUser;
  if (firebaseUser == null) return;

  final uid = firebaseUser.uid;
  final payload = <String, dynamic>{
    'id': uid,
    if (profile.displayName.isNotEmpty) 'displayName': profile.displayName,
    if (profile.email != null) 'email': profile.email,
    'focusCategories': List<String>.from(profile.focusCategories),
    'experienceLevel': profile.experienceLevel,
    'dailyAvailableMinutes': profile.dailyAvailableMinutes,
    if (profile.environment != null) 'environment': profile.environment,
    if (profile.preferredReminderTime != null)
      'preferredReminderTime': profile.preferredReminderTime,
    if (profile.eveningReminderTime != null)
      'eveningReminderTime': profile.eveningReminderTime,
    'notificationsEnabled': profile.notificationsEnabled,
    'updatedAt': DateTime.now().toUtc().toIso8601String(),
  };

  await FirebaseFirestore.instance
      .collection('users')
      .doc(uid)
      .set(payload, SetOptions(merge: true));
}

final userProfileRepositoryProvider = Provider<UserProfileRepository>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return UserProfileRepository(
    prefs: prefs,
    remoteSync: _useMockMode ? null : _syncProfileToFirestore,
  );
});

/// Holds and persists the active user's [UserProfile].
class UserProfileNotifier extends Notifier<UserProfile?> {
  @override
  UserProfile? build() {
    final repo = ref.watch(userProfileRepositoryProvider);
    final authUser = ref.watch(authStateProvider).valueOrNull;
    final stored = repo.readLocal(authUser?.id);
    if (stored != null) {
      return stored;
    }
    if (authUser == null) {
      return null;
    }
    return UserProfile(
      id: authUser.id,
      displayName: authUser.displayName ?? '',
      email: authUser.email,
    );
  }

  /// Updates onboarding personalization preferences and persists them locally
  /// (plus Cloud Firestore when signed into Firebase).
  Future<UserProfile> saveOnboardingPreferences({
    required List<String> focusCategories,
    required String experienceLevel,
    required int dailyAvailableMinutes,
    required String environment,
    required String preferredReminderTime,
    required String eveningReminderTime,
    bool notificationsEnabled = true,
  }) async {
    final repo = ref.read(userProfileRepositoryProvider);
    final authUser = ref.read(authStateProvider).valueOrNull;
    final now = DateTime.now().toUtc();
    final current = state;

    final resolvedId = (authUser?.id.isNotEmpty ?? false)
        ? authUser!.id
        : (current?.id ?? 'local-user');

    final base =
        current ??
        UserProfile(
          id: resolvedId,
          displayName: authUser?.displayName ?? '',
          email: authUser?.email,
          createdAt: now,
        );

    final updated = base.copyWith(
      id: resolvedId,
      displayName: base.displayName.isEmpty && authUser?.displayName != null
          ? authUser!.displayName
          : base.displayName,
      email: base.email ?? authUser?.email,
      focusCategories: List<String>.unmodifiable(focusCategories),
      experienceLevel: experienceLevel,
      dailyAvailableMinutes: dailyAvailableMinutes,
      environment: environment,
      preferredReminderTime: preferredReminderTime,
      eveningReminderTime: eveningReminderTime,
      notificationsEnabled: notificationsEnabled,
      createdAt: base.createdAt ?? now,
      updatedAt: now,
    );

    state = updated;
    await repo.save(updated);
    return updated;
  }

  Future<void> saveProfile(UserProfile profile) async {
    final repo = ref.read(userProfileRepositoryProvider);
    state = profile;
    await repo.save(profile);
  }
}

final userProfileProvider = NotifierProvider<UserProfileNotifier, UserProfile?>(
  UserProfileNotifier.new,
);
