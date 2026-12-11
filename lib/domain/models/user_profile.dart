import 'package:material_ui/material_ui.dart';

import 'avatar_config.dart';

/// A user's public profile (`users/{uid}`). It never contains an email address
/// or any device token.
@immutable
class UserProfile {
  const UserProfile({
    required this.uid,
    required this.username,
    required this.displayName,
    required this.hussCode,
    this.status = '',
    this.avatar = AvatarConfig.defaults,
  });

  final String uid;
  final String username;
  final String displayName;
  final String hussCode;
  final String status;
  final AvatarConfig avatar;

  UserProfile copyWith({
    String? displayName,
    String? status,
    String? hussCode,
    AvatarConfig? avatar,
  }) {
    return UserProfile(
      uid: uid,
      username: username,
      displayName: displayName ?? this.displayName,
      hussCode: hussCode ?? this.hussCode,
      status: status ?? this.status,
      avatar: avatar ?? this.avatar,
    );
  }

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      uid: map['uid'] as String? ?? '',
      username: map['username'] as String? ?? '',
      displayName: map['displayName'] as String? ?? '',
      hussCode: map['hussCode'] as String? ?? '',
      status: map['status'] as String? ?? '',
      avatar: AvatarConfig.fromMap(
        (map['avatar'] as Map?)?.cast<String, dynamic>(),
      ),
    );
  }
}
