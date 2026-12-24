import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/motion/motion.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/shared_clock.dart';
import '../../../core/widgets/block.dart';
import '../../../core/widgets/blocky_character.dart';
import '../../../core/widgets/presence.dart';
import '../../../domain/models/connection.dart';
import '../together_providers.dart';

/// Where somebody is in the world, from the `where` document of a couple:
/// `{uid: {l: level, n: when}}`. It is written when they change places and once
/// a minute while they stay, so an old one means they left.
@immutable
class Whereabouts {
  const Whereabouts(this.level, this.at);
  final String level;
  final int at;

  static const beat = Duration(seconds: 60), stale = Duration(seconds: 150);

  bool fresh(DateTime now) =>
      level.isNotEmpty &&
      (now.millisecondsSinceEpoch - at).abs() < stale.inMilliseconds;

  static Whereabouts? of(String data, String uid) {
    if (data.isEmpty) return null;
    try {
      final m = (jsonDecode(data) as Map)[uid];
      if (m is! Map) return null;
      return Whereabouts('${m['l'] ?? ''}', (m['n'] as num?)?.toInt() ?? 0);
    } catch (_) {
      return null;
    }
  }

  /// The document with [uid] now in [level] (empty when leaving).
  static String write(String? data, String uid, String level, DateTime now) {
    var m = <String, dynamic>{};
    try {
      if (data != null && data.isNotEmpty) {
        m = Map<String, dynamic>.from(jsonDecode(data) as Map);
      }
    } catch (_) {}
    m[uid] = {'l': level, 'n': now.millisecondsSinceEpoch};
    return jsonEncode(m);
  }
}

/// "at Hiromitsu", for a sentence.
String placeText(String level) => switch (level) {
  'home' => 'at home',
  'home2' => 'upstairs at home',
  'town' => 'on Main Street',
  'cafe' => 'at Sunny Cafe',
  'hiromitsu' => 'at Hiromitsu',
  'mall' => 'at the mall',
  'mall2' => 'on the cinema floor',
  'cinema' => 'in the cinema',
  'beach' => 'at Sunset Beach',
  'fair' => 'at the Starlight Fair',
  _ => 'out and about',
};

/// The level [uid] is in right now, or null when they are not in the world.
String? watchWhere(WidgetRef ref, String uid) {
  final s = watchPresence(ref, uid);
  // Only people with the app open can be there, so nobody else costs a read.
  if (!(s.presence?.isOnline(s.now) ?? false)) return null;
  final doc = ref.watch(liveProvider((otherUid: uid, game: 'where'))).value;
  final w = doc == null ? null : Whereabouts.of(doc.data, uid);
  return w != null && w.fresh(s.now.add(SharedClock.skew)) ? w.level : null;
}

/// "Bobby is in your little world", with a way to join them. Nothing at all
/// while nobody is there.
class InTheWorld extends ConsumerWidget {
  const InTheWorld({
    super.key,
    required this.people,
    this.margin = const EdgeInsets.fromLTRB(16, 0, 16, 10),
  });

  final List<Connection> people;
  final EdgeInsets margin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Connection? who;
    var level = '';
    for (final c in people.take(12)) {
      final at = watchWhere(ref, c.other.uid);
      if (at != null && who == null) {
        who = c;
        level = at;
      }
    }
    return AnimatedSize(
      duration: reducedMotion(context) ? Duration.zero : Motion.base,
      curve: Motion.curve,
      alignment: Alignment.topCenter,
      child: who == null
          ? const SizedBox(width: double.infinity)
          : Padding(padding: margin, child: _card(context, who, level)),
    );
  }

  Widget _card(BuildContext context, Connection c, String level) {
    final uid = c.other.uid;
    void join() {
      HapticFeedback.selectionClick();
      context.push('${Routes.together}/$uid/home?join=1');
    }

    return Semantics(
      liveRegion: true,
      child: BlockCard(
        onTap: join,
        color: Color.lerp(AppColors.card, AppColors.accent, .16),
        padding: const EdgeInsets.fromLTRB(10, 8, 12, 8),
        child: Row(
          children: [
            AvatarBadge(config: c.other.avatar, size: 42, ring: true),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${c.other.displayName} is in your little world',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  Text(
                    'Right now ${placeText(level)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: AppColors.textMuted, fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'Join',
              style: TextStyle(
                color: AppColors.accent,
                fontWeight: FontWeight.w800,
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: AppColors.accent),
          ],
        ),
      ),
    );
  }
}
