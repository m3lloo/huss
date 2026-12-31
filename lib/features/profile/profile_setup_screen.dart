import 'dart:math' as math;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/utils/text_limit.dart';
import '../../app/session.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/validators.dart';
import '../../domain/models/auth_user.dart';
import '../../domain/models/avatar_config.dart';
import '../../core/motion/motion.dart';
import '../../core/widgets/blocky_character.dart';
import '../../core/widgets/scene.dart';
import '../auth/auth_widgets.dart';
import 'character_builder.dart';

/// A starting look for each body type, with random colours.
AvatarConfig _preset(int body) {
  const r = AvatarConfig();
  return switch (body) {
    1 => r.copyWith(
      body: 1,
      hair: 5,
      top: 5,
      bottom: 2,
      shoes: 3,
      face: 5,
      accessories: 0,
    ),
    2 => r.copyWith(
      body: 2,
      hair: 4,
      top: 1,
      bottom: 3,
      shoes: 0,
      face: 0,
      accessories: 0,
    ),
    _ => r.copyWith(
      body: 0,
      hair: 0,
      top: 0,
      bottom: 0,
      shoes: 0,
      face: 0,
      accessories: 0,
    ),
  };
}

enum _NameCheck { idle, checking, available, taken, failed }

/// First-run setup: build a character, pick a username and display name.
/// Creating the profile also reserves the username and generates the unique
/// HUSS code in one transaction.
class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  final _form = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _displayName = TextEditingController();
  final _status = TextEditingController();
  AvatarConfig _avatar = _preset(0);
  int _step = 0;
  Timer? _debounce;
  _NameCheck _check = _NameCheck.idle;
  String _checkedName = '';
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _debounce?.cancel();
    _username.dispose();
    _displayName.dispose();
    _status.dispose();
    super.dispose();
  }

  void _onUsernameChanged(String raw) {
    _debounce?.cancel();
    final name = Validators.normalizeUsername(raw);
    if (Validators.username(raw) != null) {
      setState(() => _check = _NameCheck.idle);
      return;
    }
    setState(() => _check = _NameCheck.checking);
    _debounce = Timer(const Duration(milliseconds: 500), () async {
      try {
        final free = await ref
            .read(profileRepositoryProvider)
            .isUsernameAvailable(name);
        if (!mounted || Validators.normalizeUsername(_username.text) != name) {
          return;
        }
        setState(() {
          _checkedName = name;
          _check = free ? _NameCheck.available : _NameCheck.taken;
        });
      } catch (_) {
        if (mounted) setState(() => _check = _NameCheck.failed);
      }
    });
  }

  String? _usernameError(String? v) {
    final local = Validators.username(v);
    if (local != null) return local;
    final name = Validators.normalizeUsername(v ?? '');
    if (_check == _NameCheck.taken && _checkedName == name) {
      return 'That username is taken';
    }
    return null;
  }

  Widget? _usernameSuffix() {
    switch (_check) {
      case _NameCheck.checking:
        return Padding(
          padding: const EdgeInsets.all(14),
          child: SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: AppColors.accent,
            ),
          ),
        );
      case _NameCheck.available:
        return Icon(Icons.check_circle_rounded, color: AppColors.success);
      case _NameCheck.taken:
        return Icon(Icons.cancel_rounded, color: AppColors.error);
      case _NameCheck.idle:
      case _NameCheck.failed:
        return null;
    }
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final session = ref.read(sessionProvider);
    final uid = session.user?.uid;
    if (uid == null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(profileRepositoryProvider)
          .createProfile(
            uid: uid,
            username: Validators.normalizeUsername(_username.text),
            displayName: _displayName.text.trim(),
            status: _status.text.trim(),
            avatar: _avatar,
          );
      // The session picks up the new profile and the router moves on.
    } on AppFailure catch (e) {
      if (mounted) {
        setState(() {
          _error = e.message;
          _check = _NameCheck.idle;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Something went wrong. Please try again.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _next() {
    FocusScope.of(context).unfocus();
    if (_step < 2) setState(() => _step++);
  }

  @override
  Widget build(BuildContext context) {
    const titles = [
      'First, who are you?',
      'Make your character',
      'Almost there',
    ];
    const subs = [
      'Pick the build for your character. You can change everything later.',
      'Hair, clothes, face. This is who your friends will see.',
      'Choose a name and a username your friends can find.',
    ];
    // Back goes one step back, as the arrow does, and only then out of HUSS.
    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_busy) setState(() => _step--);
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 24, 0),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: _step == 0 ? 'Sign out' : 'Back',
                      onPressed: _busy
                          ? null
                          : () => _step == 0
                                ? ref.read(authRepositoryProvider).signOut()
                                : setState(() => _step--),
                      icon: Icon(
                        _step == 0
                            ? Icons.logout_rounded
                            : Icons.arrow_back_rounded,
                      ),
                    ),
                    const Spacer(),
                    Semantics(
                      label: 'Step ${_step + 1} of 3',
                      child: Row(
                        children: [
                          for (var i = 0; i < 3; i++)
                            AnimatedContainer(
                              duration: Motion.base,
                              curve: Motion.curve,
                              margin: const EdgeInsets.only(left: 6),
                              width: i == _step ? 28 : 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: i <= _step
                                    ? AppColors.accent
                                    : AppColors.border,
                                borderRadius: BorderRadius.circular(5),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, box) => SingleChildScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            titles[_step],
                            style: Theme.of(context).textTheme.displaySmall,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          subs[_step],
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 16,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 20),
                        AnimatedSwitcher(
                          duration: reducedMotion(context)
                              ? Duration.zero
                              : Motion.base,
                          switchInCurve: Motion.curve,
                          transitionBuilder: (child, a) => FadeTransition(
                            opacity: a,
                            child: SlideTransition(
                              position: Tween(
                                begin: const Offset(0.04, 0),
                                end: Offset.zero,
                              ).animate(a),
                              child: child,
                            ),
                          ),
                          child: KeyedSubtree(
                            key: ValueKey(_step),
                            child: _stepBody(box.maxWidth - 48, box.maxHeight),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 4, 24, 16),
                child: _step < 2
                    ? FilledButton(
                        onPressed: _next,
                        child: Text(_step == 0 ? 'Continue' : 'Looks good'),
                      )
                    : BusyButton(
                        label: "Let's go",
                        busy: _busy,
                        onPressed: _submit,
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _stepBody(double width, double height) {
    switch (_step) {
      case 0:
        const labels = ['Boy', 'Girl', 'Neutral'];
        const icons = [
          Icons.male_rounded,
          Icons.female_rounded,
          Icons.transgender_rounded,
        ];
        final colW = (width - 20) / 3;
        final h = (colW / 0.72).clamp(120.0, 230.0);
        // The one you picked, large, whenever the screen has room for it.
        final stage = math.min(340.0, height - h - 250);
        final choices = Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < 3; i++) ...[
              if (i > 0) const SizedBox(width: 10),
              Expanded(
                child: Semantics(
                  button: true,
                  selected: _avatar.body == i,
                  label: labels[i],
                  child: GestureDetector(
                    onTap: () => setState(
                      () => _avatar = _avatar.body == i
                          ? _avatar
                          : _preset(i).copyWith(skin: _avatar.skin),
                    ),
                    child: ExcludeSemantics(
                      child: Column(
                        children: [
                          AnimatedContainer(
                            duration: Motion.base,
                            curve: Motion.curve,
                            height: h + 24,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(28),
                              color: _avatar.body == i
                                  ? AppColors.accentSoft
                                  : AppColors.surface,
                              border: Border.all(
                                color: _avatar.body == i
                                    ? AppColors.accent
                                    : Colors.transparent,
                                width: 2.5,
                              ),
                            ),
                            child: IdleBlockyCharacter(
                              height: h,
                              animate: _avatar.body == i,
                              config: _avatar.body == i
                                  ? _avatar
                                  : _preset(i).copyWith(
                                      skin: _avatar.skin,
                                      shirt: 0,
                                      pants: 0,
                                    ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  icons[i],
                                  size: 20,
                                  color: _avatar.body == i
                                      ? AppColors.accent
                                      : AppColors.textMuted,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  labels[i],
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: _avatar.body == i
                                        ? AppColors.text
                                        : AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        );
        if (stage < 160) return choices;
        return Column(
          children: [
            SizedBox(
              height: stage,
              width: double.infinity,
              child: Scene(
                child: AnimatedSwitcher(
                  transitionBuilder: fadeSwitch,
                  duration: reducedMotion(context)
                      ? Duration.zero
                      : Motion.base,
                  child: Align(
                    key: ValueKey(_avatar.body),
                    alignment: const Alignment(0, 0.7),
                    child: IdleBlockyCharacter(
                      height: stage * 0.86,
                      config: _avatar,
                      interactive: true,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            choices,
          ],
        );
      case 1:
        return CharacterBuilder(
          config: _avatar,
          onChanged: (c) => setState(() => _avatar = c),
        );
      default:
        return Column(
          children: [
            Center(
              child: IdleBlockyCharacter(
                height: 170,
                config: _avatar,
                interactive: true,
              ),
            ),
            const SizedBox(height: 8),
            FormError(_error),
            Form(
              key: _form,
              child: Column(
                children: [
                  TextFormField(
                    controller: _displayName,
                    textInputAction: TextInputAction.next,
                    textCapitalization: TextCapitalization.words,
                    maxLength: 30,
                    inputFormatters: const [TextLimit(30)],
                    validator: Validators.displayName,
                    decoration: const InputDecoration(
                      labelText: 'Display name',
                      counterText: '',
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _username,
                    textInputAction: TextInputAction.next,
                    autocorrect: false,
                    maxLength: 20,
                    onChanged: _onUsernameChanged,
                    validator: _usernameError,
                    decoration: InputDecoration(
                      labelText: 'Username',
                      prefixText: '@',
                      helperText:
                          'Letters, numbers and _ . You can share this.',
                      counterText: '',
                      suffixIcon: _usernameSuffix(),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _status,
                    textInputAction: TextInputAction.done,
                    maxLength: 60,
                    inputFormatters: const [TextLimit(60)],
                    validator: Validators.status,
                    decoration: const InputDecoration(
                      labelText: 'Status (optional)',
                      counterText: '',
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
    }
  }
}
