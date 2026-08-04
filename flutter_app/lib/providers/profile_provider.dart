import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/settings_models.dart';

class ProfileState {
  final String name;
  final String email;
  final DateTime memberSince;
  final SignLanguage preferredLanguage;

  const ProfileState({
    required this.name,
    required this.email,
    required this.memberSince,
    this.preferredLanguage = SignLanguage.asl,
  });

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    final first = parts.first[0];
    final last = parts.length > 1 && parts.last.isNotEmpty
        ? parts.last[0]
        : '';
    return (first + last).toUpperCase();
  }

  ProfileState copyWith({
    String? name,
    String? email,
    SignLanguage? preferredLanguage,
  }) {
    return ProfileState(
      name: name ?? this.name,
      email: email ?? this.email,
      memberSince: memberSince,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
    );
  }
}

/// The signed-in user's profile, edited from the Profile screen.
///
/// TODO(auth): SignaLink has no backend/auth yet, so this is local-only
/// state seeded with a placeholder identity. Replace with a real user
/// session once an auth service exists.
class ProfileNotifier extends Notifier<ProfileState> {
  @override
  ProfileState build() => ProfileState(
    name: 'Alex Johnson',
    email: 'alex@example.com',
    memberSince: DateTime(2026, 1, 15),
  );

  void updateProfile({required String name, required String email}) {
    state = state.copyWith(name: name, email: email);
  }

  void setPreferredLanguage(SignLanguage language) {
    state = state.copyWith(preferredLanguage: language);
  }

  void reset() {
    state = ProfileState(
      name: 'Alex Johnson',
      email: 'alex@example.com',
      memberSince: DateTime(2026, 1, 15),
    );
  }
}

final profileProvider = NotifierProvider<ProfileNotifier, ProfileState>(
  ProfileNotifier.new,
);
