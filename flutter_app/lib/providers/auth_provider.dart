import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';

import 'shared_preferences_provider.dart';

const _currentUserIdPrefsKey = 'current_user_id';

/// Thrown by [signUp]/[logIn] with a message safe to show directly in the
/// Auth screen's inline validation UI.
class AuthException implements Exception {
  final String message;
  const AuthException(this.message);
}

/// The signed-in user's id, or null if signed out. Read from
/// shared_preferences on first access (main.dart already loads
/// shared_preferences and overrides [sharedPreferencesProvider] before
/// `runApp`, so this reflects the saved session synchronously on app
/// start), then updated in memory by [signUp]/[logIn]/[signOut].
class CurrentUserNotifier extends Notifier<String?> {
  @override
  String? build() =>
      ref.read(sharedPreferencesProvider).getString(_currentUserIdPrefsKey);

  void setUserId(String? userId) => state = userId;
}

final currentUserProvider = NotifierProvider<CurrentUserNotifier, String?>(
  CurrentUserNotifier.new,
);

/// The signed-in user's display name, looked up live from the 'users' Hive
/// box — null if signed out or the record is somehow missing.
final currentUserNameProvider = Provider<String?>((ref) {
  final userId = ref.watch(currentUserProvider);
  if (userId == null) return null;
  final raw = Hive.box('users').get(userId);
  if (raw == null) return null;
  return Map<String, dynamic>.from(raw as Map)['name'] as String?;
});

String _hashPassword(String password) =>
    sha256.convert(utf8.encode(password)).toString();

/// The stored 'email' field doubles as a flexible login identifier — an
/// account can be registered under either a real email address or a bare
/// username; [logIn] matches against whichever one was used at signup,
/// normalized the same way (trimmed, lowercased) on both ends.
Map<String, dynamic>? _findUserByIdentifier(
  Box box,
  String normalizedIdentifier,
) {
  for (final raw in box.values) {
    final map = Map<String, dynamic>.from(raw as Map);
    if (map['email'] == normalizedIdentifier) return map;
  }
  return null;
}

Future<void> _setSession(WidgetRef ref, String userId) async {
  await ref
      .read(sharedPreferencesProvider)
      .setString(_currentUserIdPrefsKey, userId);
  ref.read(currentUserProvider.notifier).setUserId(userId);
}

/// Creates a new local account and signs it in. Throws [AuthException] if
/// the email/username is already registered.
Future<void> signUp(
  WidgetRef ref, {
  required String name,
  required String identifier,
  required String password,
}) async {
  final box = Hive.box('users');
  final normalizedIdentifier = identifier.trim().toLowerCase();
  if (_findUserByIdentifier(box, normalizedIdentifier) != null) {
    throw const AuthException(
      'An account with this email/username already exists.',
    );
  }
  final userId = const Uuid().v4();
  await box.put(userId, {
    'userId': userId,
    'name': name.trim(),
    'email': normalizedIdentifier,
    'passwordHash': _hashPassword(password),
    'avatarPath': null,
  });
  await _setSession(ref, userId);
}

/// Signs in an existing account. Throws [AuthException] if the
/// email/username isn't registered or the password doesn't match.
Future<void> logIn(
  WidgetRef ref, {
  required String identifier,
  required String password,
}) async {
  final box = Hive.box('users');
  final normalizedIdentifier = identifier.trim().toLowerCase();
  final user = _findUserByIdentifier(box, normalizedIdentifier);
  if (user == null) {
    throw const AuthException('No account found for that email/username.');
  }
  if (user['passwordHash'] != _hashPassword(password)) {
    throw const AuthException('Incorrect password.');
  }
  await _setSession(ref, user['userId'] as String);
}

/// Clears the saved session only — the account and its history stay in
/// Hive so the user can log back in.
Future<void> signOut(WidgetRef ref) async {
  await ref.read(sharedPreferencesProvider).remove(_currentUserIdPrefsKey);
  ref.read(currentUserProvider.notifier).setUserId(null);
}
