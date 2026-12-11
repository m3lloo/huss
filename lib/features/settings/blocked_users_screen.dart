import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/session.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/offline_banner.dart';
import '../../core/widgets/blocky_character.dart';
import '../../core/widgets/ui.dart';
import '../../core/widgets/states.dart';
import '../../domain/models/auth_user.dart';
import '../../domain/models/user_profile.dart';
import 'sub_screen.dart';

final blockedProvider = StreamProvider.autoDispose<List<UserProfile>>((ref) {
  final uid = ref.watch(sessionProvider).user?.uid;
  if (uid == null) return Stream.value(const <UserProfile>[]);
  return ref.watch(connectionRepositoryProvider).watchBlocked(uid);
});

class BlockedUsersScreen extends ConsumerWidget {
  const BlockedUsersScreen({super.key});

  Future<void> _unblock(
    BuildContext context,
    WidgetRef ref,
    UserProfile p,
  ) async {
    final me = ref.read(sessionProvider).user?.uid ?? '';
    try {
      await ref
          .read(connectionRepositoryProvider)
          .unblock(myUid: me, targetUid: p.uid);
      if (context.mounted) showSnack(context, 'Unblocked @${p.username}');
    } on AppFailure catch (e) {
      if (context.mounted) showSnack(context, e.message);
    } catch (_) {
      if (context.mounted)
        showSnack(context, 'Something went wrong. Please try again.');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(blockedProvider);
    return async.when(
      loading: () =>
          const SubScreen(title: 'Blocked people', children: [LoadingState()]),
      error: (_, _) => SubScreen(
        title: 'Blocked people',
        children: [
          ErrorState(
            message: 'Could not load blocked users.',
            onRetry: () => ref.invalidate(blockedProvider),
          ),
        ],
      ),
      data: (list) => SubScreen(
        title: 'Blocked people',
        children: list.isEmpty
            ? const [
                SizedBox(height: 40),
                EmptyState(
                  icon: Icons.block_rounded,
                  title: 'Nobody is blocked',
                  message:
                      'People you block cannot HUSS you or send you requests.',
                ),
              ]
            : [
                for (final p in list)
                  InfoRow(
                    dividerIndent: 92,
                    padding: const EdgeInsets.fromLTRB(24, 10, 24, 10),
                    leading: AvatarBadge(config: p.avatar, size: 52),
                    title: p.displayName,
                    subtitle: '@${p.username}',
                    trailing: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 44),
                      ),
                      onPressed: isOnline(ref)
                          ? () => _unblock(context, ref, p)
                          : null,
                      child: const Text('Unblock'),
                    ),
                  ),
              ],
      ),
    );
  }
}
