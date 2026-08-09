import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'auth_provider.dart';

class ProfileState {
  final String name;
  final String email;
  final String? avatarPath;

  const ProfileState({
    required this.name,
    required this.email,
    this.avatarPath,
  });

  String get initials {
    final trimmed = name.trim();
    return trimmed.isEmpty ? '?' : trimmed[0].toUpperCase();
  }

  ProfileState copyWith({String? name, String? email, String? avatarPath}) {
    return ProfileState(
      name: name ?? this.name,
      email: email ?? this.email,
      avatarPath: avatarPath ?? this.avatarPath,
    );
  }
}

/// The signed-in user's editable profile — name/email/avatarPath, read
/// from and written to their record in the 'users' Hive box (see
/// auth_provider.dart), keyed by [currentUserProvider]'s userId. Edited
/// from the Profile screen, reached only via the Settings profile card.
class ProfileNotifier extends Notifier<ProfileState> {
  Box get _box => Hive.box('users');

  @override
  ProfileState build() {
    final userId = ref.watch(currentUserProvider);
    if (userId == null) return const ProfileState(name: '', email: '');
    final raw = _box.get(userId);
    if (raw == null) return const ProfileState(name: '', email: '');
    final map = Map<String, dynamic>.from(raw as Map);
    return ProfileState(
      name: map['name'] as String? ?? '',
      email: map['email'] as String? ?? '',
      avatarPath: map['avatarPath'] as String?,
    );
  }

  Map<String, dynamic> _currentRecord(String userId) {
    final raw = _box.get(userId);
    return raw != null
        ? Map<String, dynamic>.from(raw as Map)
        : <String, dynamic>{'userId': userId};
  }

  /// Persists display name and email so they survive app restarts — read
  /// back in [build] on the next launch, same pattern as [setAvatarPath].
  void updateProfile({required String name, required String email}) {
    final userId = ref.read(currentUserProvider);
    if (userId == null) return;
    final record = _currentRecord(userId)
      ..['name'] = name
      ..['email'] = email;
    _box.put(userId, record);
    state = state.copyWith(name: name, email: email);
  }

  /// Persists the picked avatar's local file path so it survives app
  /// restarts — read back in [build] on the next launch.
  void setAvatarPath(String path) {
    final userId = ref.read(currentUserProvider);
    if (userId == null) return;
    final record = _currentRecord(userId)..['avatarPath'] = path;
    _box.put(userId, record);
    state = state.copyWith(avatarPath: path);
  }
}

final profileProvider = NotifierProvider<ProfileNotifier, ProfileState>(
  ProfileNotifier.new,
);
