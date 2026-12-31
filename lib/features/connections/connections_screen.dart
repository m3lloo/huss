import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../app/session.dart';
import '../../core/motion/motion.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/block.dart';
import '../../core/widgets/blocky_character.dart';
import '../../core/widgets/scene.dart';
import '../../core/widgets/states.dart';
import '../../core/widgets/offline_banner.dart';
import '../../core/widgets/presence.dart';
import '../../core/widgets/ui.dart';
import '../../core/settings/app_settings.dart';

import 'package:share_plus/share_plus.dart';

import '../../domain/models/auth_user.dart';
import '../../domain/models/connection.dart';
import '../../domain/models/user_profile.dart';

void _snack(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(SnackBar(content: Text(message)));
}

String _failure(Object e) =>
    e is AppFailure ? e.message : 'Something went wrong. Please try again.';

class ConnectionsScreen extends ConsumerStatefulWidget {
  const ConnectionsScreen({super.key});

  @override
  ConsumerState<ConnectionsScreen> createState() => _ConnectionsScreenState();
}

class _ConnectionsScreenState extends ConsumerState<ConnectionsScreen> {
  int _mode = 0; // 0 = my people, 1 = add someone

  /// The code scanned from the header, and how many that makes.
  String? _scanned;
  int _scans = 0;

  Future<void> _scan() async {
    final code = await context.push<String>(Routes.scanQr);
    if (code == null || !mounted) return;
    setState(() {
      _mode = 1;
      _scanned = code;
      _scans++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final online = isOnline(ref);
    final requests =
        ref
            .watch(connectionsProvider)
            .value
            ?.where((c) => c.isIncomingRequest)
            .length ??
        0;
    return Column(
      children: [
        TabHeader(
          eyebrow: 'Your circle',
          title: 'People',
          actions: [
            SoftIconButton(
              icon: Icons.map_rounded,
              tooltip: 'Map',
              onPressed: () => context.push(Routes.map),
            ),
            SoftIconButton(
              icon: Icons.qr_code_scanner_rounded,
              tooltip: 'Scan a QR code',
              onPressed: online ? _scan : null,
            ),
            SoftIconButton(
              icon: Icons.qr_code_2_rounded,
              tooltip: 'My QR code',
              onPressed: online ? () => context.push(Routes.myQr) : null,
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: SegmentedPills<int>(
            value: _mode,
            onChanged: (v) => setState(() {
              _mode = v;
              _scanned = null;
            }),
            options: [
              (
                0,
                requests > 0 ? 'My people ($requests new)' : 'My people',
                Icons.people_alt_rounded,
              ),
              (1, 'Add someone', Icons.person_add_alt_1_rounded),
            ],
          ),
        ),
        Expanded(
          child: AnimatedSwitcher(
            transitionBuilder: fadeSwitch,
            duration: Motion.base,
            switchInCurve: Motion.curve,
            child: _mode == 0
                ? const _SearchableConnections(key: ValueKey('people'))
                : _AddSomeoneTab(
                    key: ValueKey(('add', _scans)),
                    code: _scanned,
                  ),
          ),
        ),
      ],
    );
  }
}

class _AddSomeoneTab extends ConsumerStatefulWidget {
  const _AddSomeoneTab({super.key, this.code});

  /// Looked up right away.
  final String? code;

  @override
  ConsumerState<_AddSomeoneTab> createState() => _AddSomeoneTabState();
}

class _AddSomeoneTabState extends ConsumerState<_AddSomeoneTab> {
  final _controller = TextEditingController();
  String? _error;
  bool _busy = false;
  UserProfile? _found;
  String? _sentNote;

  @override
  void initState() {
    super.initState();
    final code = widget.code;
    if (code == null) return;
    _controller.text = code;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_search());
    });
  }

  Future<void> _search() async {
    final session = ref.read(sessionProvider);
    final code = _controller.text;
    setState(() {
      _busy = true;
      _error = null;
      _found = null;
      _sentNote = null;
    });
    try {
      final p = await ref.read(connectionRepositoryProvider).findByCode(code);
      // Another code was typed meanwhile: this is not the person it is for.
      if (!mounted || _controller.text != code) return;
      setState(() {
        if (p == null) {
          _error = 'No one has that HUSS code. Check the number and try again.';
        } else if (p.uid == session.user?.uid) {
          _error = 'That is your own HUSS code.';
        } else {
          _found = p;
        }
      });
    } catch (e) {
      if (mounted && _controller.text == code) {
        setState(() => _error = _failure(e));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _add() async {
    final me = ref.read(sessionProvider).user?.uid;
    final target = _found;
    if (me == null || target == null) return;
    setState(() => _busy = true);
    try {
      await ref
          .read(connectionRepositoryProvider)
          .sendRequest(myUid: me, target: target);
      if (!mounted) return;
      setState(() {
        _sentNote = 'Request sent to @${target.username}.';
        _found = null;
        _controller.clear();
      });
    } catch (e) {
      if (mounted) setState(() => _error = _failure(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _scan() async {
    final code = await context.push<String>(Routes.scanQr);
    if (code == null || !mounted) return;
    setState(() => _controller.text = code);
    await _search();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final digits = (data?.text ?? '').replaceAll(RegExp(r'\D'), '');
    if (!mounted) return;
    setState(() {
      _controller.text = digits.length > 6 ? digits.substring(0, 6) : digits;
      _error = digits.isEmpty
          ? 'Nothing to paste. Copy a HUSS code first.'
          : null;
      // Whoever is shown belongs to the code that was there before.
      _found = null;
      _sentNote = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final online = isOnline(ref);
    final valid = _controller.text.length == 6;
    final me = ref.watch(sessionProvider).profile;
    return ListView(
      padding: EdgeInsets.fromLTRB(20, 20, 20, navClearance(context)),
      children: [
        Text('Enter their HUSS code', style: displayStyle(24)),
        const SizedBox(height: 4),
        Text(
          'A 6-digit number, like 482917.',
          style: TextStyle(color: AppColors.textMuted),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _controller,
          keyboardType: TextInputType.number,
          maxLength: 6,
          textAlign: TextAlign.center,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onChanged: (_) => setState(() {
            _error = null;
            _found = null;
            _sentNote = null;
          }),
          style: displayStyle(36).copyWith(letterSpacing: 10),
          decoration: InputDecoration(
            counterText: '',
            hintText: '000000',
            hintStyle: displayStyle(
              36,
              color: AppColors.border,
            ).copyWith(letterSpacing: 10),
            errorText: _error,
            contentPadding: const EdgeInsets.symmetric(vertical: 22),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
                onPressed: _paste,
                icon: const Icon(Icons.content_paste_rounded, size: 20),
                label: const Text('Paste'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
                onPressed: online ? _scan : null,
                icon: const Icon(Icons.qr_code_scanner_rounded, size: 20),
                label: const Text('Scan QR'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: valid && !_busy && online ? _search : null,
          child: _busy
              ? SizedBox(
                  height: 22,
                  width: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    color: AppColors.textMuted,
                  ),
                )
              : Text(valid ? 'Find them' : 'Enter 6 digits'),
        ),
        if (!online)
          const OfflineHint(text: 'You need a connection to find people.'),
        if (_sentNote != null)
          Padding(
            padding: const EdgeInsets.only(top: 20),
            child: Row(
              children: [
                Icon(Icons.check_circle_rounded, color: AppColors.success),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _sentNote!,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
        if (_found != null)
          FadeSlideIn(
            child: Padding(
              padding: const EdgeInsets.only(top: 24),
              child: Column(
                children: [
                  SizedBox(
                    height: 220,
                    width: double.infinity,
                    child: Scene(
                      child: Align(
                        alignment: const Alignment(0, 0.8),
                        child: IdleBlockyCharacter(
                          height: 190,
                          config: _found!.avatar,
                          interactive: true,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(_found!.displayName, style: displayStyle(26)),
                  Text(
                    '@${_found!.username}',
                    style: TextStyle(
                      color: AppColors.accent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (_found!.status.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      _found!.status,
                      style: TextStyle(color: AppColors.textMuted),
                    ),
                  ],
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: _busy || !online ? null : _add,
                    icon: const Icon(Icons.person_add_alt_1_rounded),
                    label: const Text('Send request'),
                  ),
                ],
              ),
            ),
          ),
        if (me != null) ...[
          const SizedBox(height: 32),
          BlockCard(
            color: AppColors.accent,
            padding: const EdgeInsets.all(20),
            child: SizedBox(
              width: double.infinity,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Your code',
                    style: TextStyle(
                      color: AppColors.onAccent,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '${me.hussCode.substring(0, 3)} ${me.hussCode.substring(3)}',
                      style: displayStyle(
                        46,
                        color: AppColors.onAccent,
                      ).copyWith(letterSpacing: 4),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Share it so friends can find you.',
                    style: TextStyle(color: AppColors.onAccent),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 48),
                  ),
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: me.hussCode));
                    if (context.mounted) _snack(context, 'Code copied');
                  },
                  icon: const Icon(Icons.copy_rounded, size: 20),
                  label: const Text('Copy'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 48),
                  ),
                  onPressed: () => SharePlus.instance.share(
                    ShareParams(
                      text: 'Add me on HUSS! My code is ${me.hussCode}',
                    ),
                  ),
                  icon: const Icon(Icons.ios_share_rounded, size: 20),
                  label: const Text('Share'),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// The search box above My Connections.
class _SearchableConnections extends StatefulWidget {
  const _SearchableConnections({super.key});

  @override
  State<_SearchableConnections> createState() => _SearchableConnectionsState();
}

class _SearchableConnectionsState extends State<_SearchableConnections> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
          child: TextField(
            onChanged: (v) => setState(() => _query = v),
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Search your people',
              prefixIcon: const Icon(Icons.search_rounded),
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide(color: AppColors.accent, width: 2),
              ),
            ),
          ),
        ),
        Expanded(child: _MyConnectionsTab(query: _query)),
      ],
    );
  }
}

class _MyConnectionsTab extends ConsumerWidget {
  const _MyConnectionsTab({required this.query});

  final String query;

  Future<void> _run(
    BuildContext context,
    Future<void> Function() action,
    String done,
  ) async {
    try {
      await action();
      if (context.mounted) _snack(context, done);
    } catch (e) {
      if (context.mounted) _snack(context, _failure(e));
    }
  }

  Future<void> _confirm(
    BuildContext context,
    WidgetRef ref,
    Connection c, {
    required bool block,
  }) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          block
              ? 'Block @${c.other.username}?'
              : 'Remove @${c.other.username}?',
        ),
        content: Text(
          block
              ? 'You will be disconnected and they can no longer HUSS you or send you a request. '
                    'They are not told. You can unblock them in Privacy.'
              : 'You will stop being connected. You can add each other again later.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 48),
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(block ? 'Block' : 'Remove'),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      final me = ref.read(sessionProvider).user?.uid ?? '';
      await _run(
        context,
        () => block
            ? ref
                  .read(connectionRepositoryProvider)
                  .block(myUid: me, target: c.other)
            : ref.read(connectionRepositoryProvider).remove(connectionId: c.id),
        block ? 'Blocked @${c.other.username}' : 'Removed @${c.other.username}',
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(connectionsProvider);
    final repo = ref.read(connectionRepositoryProvider);
    final me = ref.read(sessionProvider).user?.uid ?? '';
    final settings = ref.watch(appSettingsProvider);
    final online = isOnline(ref);
    return async.when(
      loading: () => const LoadingState(),
      error: (e, _) => ErrorState(
        message: 'Could not load your connections.',
        onRetry: () => ref.invalidate(connectionsProvider),
      ),
      // The pins are a setting, which says itself when it changes.
      data: (everyone) => ListenableBuilder(
        listenable: settings,
        builder: (context, _) {
          final q = query.trim().toLowerCase().replaceFirst('@', '');
          final all = q.isEmpty
              ? everyone
              : everyone
                    .where(
                      (c) =>
                          c.other.displayName.toLowerCase().contains(q) ||
                          c.other.username.toLowerCase().contains(q),
                    )
                    .toList();
          if (everyone.isNotEmpty && all.isEmpty) {
            return const EmptyState(
              icon: Icons.search_off_rounded,
              title: 'No matches',
              message: 'Nobody in your connections matches that name.',
            );
          }
          if (all.isEmpty) {
            return const EmptyState(
              icon: Icons.people_outline_rounded,
              title: 'No connections yet',
              message: 'Add someone with their HUSS code. When they accept, they show up here.',
            );
          }
          final incoming = all.where((c) => c.isIncomingRequest).toList();
          final sent = all.where((c) => c.isSentRequest).toList();
          final connected = all.where((c) => c.isConnected).toList()
            ..sort((a, b) {
              final fa = settings.isFavorite(a.other.uid) ? 0 : 1;
              final fb = settings.isFavorite(b.other.uid) ? 0 : 1;
              if (fa != fb) return fa - fb;
              return a.other.displayName.toLowerCase().compareTo(
                b.other.displayName.toLowerCase(),
              );
            });
          var i = 0;
          return ListView(
            padding: EdgeInsets.only(top: 4, bottom: navClearance(context)),
            children: [
              if (incoming.isNotEmpty) ...[
                SectionLabel(
                  'Requests',
                  trailing: Tag(
                    '${incoming.length} new',
                    icon: Icons.mark_email_unread_rounded,
                  ),
                ),
                for (final c in incoming)
                  _PersonRow(
                    index: i++,
                    profile: c.other,
                    subtitle: 'wants to connect',
                    actions: [
                      IconButton(
                        tooltip: 'Decline',
                        onPressed: !online
                            ? null
                            : () => _run(
                                context,
                                () => repo.remove(connectionId: c.id),
                                'Request declined',
                              ),
                        icon: const Icon(Icons.close_rounded),
                      ),
                      IconButton.filled(
                        tooltip: 'Accept',
                        onPressed: !online
                            ? null
                            : () => _run(
                                context,
                                () =>
                                    repo.accept(myUid: me, connectionId: c.id),
                                'Connected with @${c.other.username}',
                              ),
                        icon: const Icon(Icons.check_rounded),
                      ),
                    ],
                  ),
              ],
              if (sent.isNotEmpty) ...[
                const SectionLabel('Waiting'),
                for (final c in sent)
                  _PersonRow(
                    index: i++,
                    profile: c.other,
                    subtitle: 'waiting for them',
                    actions: [
                      TextButton(
                        onPressed: !online
                            ? null
                            : () => _run(
                                context,
                                () => repo.remove(connectionId: c.id),
                                'Request cancelled',
                              ),
                        child: const Text('Cancel'),
                      ),
                    ],
                  ),
              ],
              if (connected.isNotEmpty) ...[
                SectionLabel(
                  'Friends',
                  trailing: Text(
                    '${connected.length}',
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                _FriendGrid(
                  first: i,
                  children: [
                    for (final c in connected)
                      _FriendCard(
                        profile: c.other,
                        pinned: settings.isFavorite(c.other.uid),
                        onTap: () =>
                            context.push('${Routes.person}/${c.other.uid}'),
                        onHuss: () =>
                            context.go('${Routes.home}?to=${c.other.uid}'),
                        menu: PopupMenuButton<String>(
                          tooltip: 'More about ${c.other.displayName}',
                          icon: Icon(
                            Icons.more_vert_rounded,
                            color: AppColors.textMuted,
                          ),
                          color: AppColors.surfaceHigh,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                          onSelected: (v) {
                            switch (v) {
                              case 'pin':
                                settings.toggleFavorite(c.other.uid);
                              case 'block':
                                _confirm(context, ref, c, block: true);
                              case 'remove':
                                _confirm(context, ref, c, block: false);
                            }
                          },
                          itemBuilder: (_) => [
                            PopupMenuItem(
                              value: 'pin',
                              child: Text(
                                settings.isFavorite(c.other.uid)
                                    ? 'Unpin from Home'
                                    : 'Pin to Home',
                              ),
                            ),
                            PopupMenuItem(
                              value: 'remove',
                              enabled: online,
                              child: const Text('Remove'),
                            ),
                            PopupMenuItem(
                              value: 'block',
                              enabled: online,
                              child: Text(
                                'Block',
                                style: TextStyle(color: AppColors.error),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// Friends side by side, as many across as fit. One per row on very narrow
/// screens or with large text.
class _FriendGrid extends StatelessWidget {
  const _FriendGrid({required this.children, required this.first});

  final List<Widget> children;

  /// How many rows came before, so the entrance carries on from them.
  final int first;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: LayoutBuilder(
      builder: (context, box) {
        final least = 146 * MediaQuery.textScalerOf(context).scale(1);
        final across = (box.maxWidth / least).floor().clamp(1, 4);
        const gap = 12.0;
        final width = (box.maxWidth - gap * (across - 1)) / across;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final (i, w) in children.indexed)
              SizedBox(
                width: width,
                child: FadeSlideIn(index: first + i, child: w),
              ),
          ],
        );
      },
    ),
  );
}

/// One friend: their character in a scene, who they are, and a HUSS key.
class _FriendCard extends StatelessWidget {
  const _FriendCard({
    required this.profile,
    required this.pinned,
    required this.onTap,
    required this.onHuss,
    required this.menu,
  });

  final UserProfile profile;
  final bool pinned;
  final VoidCallback onTap;
  final VoidCallback onHuss;
  final Widget menu;

  @override
  Widget build(BuildContext context) => BlockCard(
    radius: 26,
    padding: const EdgeInsets.all(8),
    onTap: onTap,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 132,
          width: double.infinity,
          child: Scene(
            radius: 20,
            color: profile.avatar.shirtColor,
            child: Stack(
              children: [
                Align(
                  alignment: const Alignment(0, 0.8),
                  child: IdleBlockyCharacter(
                    height: 118,
                    config: profile.avatar,
                    animate: false,
                  ),
                ),
                Positioned(
                  left: 10,
                  top: 10,
                  child: PresenceDot(uid: profile.uid, size: 16),
                ),
                Positioned(right: 0, top: 0, child: menu),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(6, 10, 0, 0),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            profile.displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: displayStyle(18, weight: FontWeight.w700),
                          ),
                        ),
                        if (pinned)
                          Padding(
                            padding: const EdgeInsets.only(left: 4),
                            child: Icon(
                              Icons.push_pin_rounded,
                              size: 14,
                              color: AppColors.accent,
                              semanticLabel: 'Pinned',
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      profile.status.isEmpty
                          ? '@${profile.username}'
                          : profile.status,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              IconButton(
                tooltip: 'Send a HUSS to ${profile.displayName}',
                onPressed: onHuss,
                padding: const EdgeInsets.only(bottom: 3),
                style: IconButton.styleFrom(
                  minimumSize: const Size(48, 48),
                  backgroundColor: AppColors.accent,
                  foregroundColor: AppColors.onAccent,
                  shape: BlockBorder(
                    edge: edgeOf(AppColors.accent),
                    radius: 16,
                    depth: 3,
                  ),
                ),
                icon: const Icon(Icons.graphic_eq_rounded),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// A request waiting on one side or the other.
class _PersonRow extends StatelessWidget {
  const _PersonRow({
    required this.index,
    required this.profile,
    required this.subtitle,
    required this.actions,
  });

  final int index;
  final UserProfile profile;
  final String subtitle;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => FadeSlideIn(
    index: index,
    child: InfoRow(
      padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
      leading: AvatarBadge(config: profile.avatar, size: 52),
      title: profile.displayName,
      subtitle: subtitle,
      trailing: Row(mainAxisSize: MainAxisSize.min, children: actions),
    ),
  );
}
