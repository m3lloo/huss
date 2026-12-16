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
    this.connectionCount = 0,
    this.joinedAt,
  });

  final String uid;
  final String username;
  final String displayName;
  final String hussCode;
  final String status;
  final AvatarConfig avatar;

  /// How many people they are connected to. Each person keeps their own
  /// count up to date while the app is open, so it is public and cheap to read.
  final int connectionCount;

  /// When the account was made, if known.
  final DateTime? joinedAt;

  UserProfile copyWith({
    String? displayName,
    String? status,
    String? hussCode,
    AvatarConfig? avatar,
    int? connectionCount,
  }) {
    return UserProfile(
      uid: uid,
      username: username,
      displayName: displayName ?? this.displayName,
      hussCode: hussCode ?? this.hussCode,
      status: status ?? this.status,
      avatar: avatar ?? this.avatar,
      connectionCount: connectionCount ?? this.connectionCount,
      joinedAt: joinedAt,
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
      connectionCount: ((map['connectionCount'] as num?)?.toInt() ?? 0).clamp(
        0,
        100000,
      ),
      joinedAt: map['createdAt'] is DateTime
          ? map['createdAt'] as DateTime
          : null,
    );
  }
}
