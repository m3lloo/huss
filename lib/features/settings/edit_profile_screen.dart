import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/offline_banner.dart';
import '../../core/utils/text_limit.dart';
import '../../app/session.dart';
import '../../core/utils/validators.dart';
import '../../domain/models/auth_user.dart';
import '../../domain/models/avatar_config.dart';
import '../auth/auth_widgets.dart';
import '../profile/character_builder.dart';
import 'sub_screen.dart';

/// Change display name, status and character. The username and HUSS code are
/// fixed here (the code has its own "New code" button in Settings).
class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _status;
  late AvatarConfig _avatar;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final p = ref.read(sessionProvider).profile;
    _name = TextEditingController(text: p?.displayName ?? '');
    _status = TextEditingController(text: p?.status ?? '');
    _avatar = p?.avatar ?? AvatarConfig.defaults;
  }

  @override
  void dispose() {
    _name.dispose();
    _status.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final uid = ref.read(sessionProvider).user?.uid;
    if (uid == null) return;
    if (!(ref.read(onlineProvider).value ?? true)) {
      // It would wait for a connection without ever saying so.
      setState(() => _error = 'No connection. Reconnect to save.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(profileRepositoryProvider)
          .updateProfile(
            uid: uid,
            displayName: _name.text.trim(),
            status: _status.text.trim(),
            avatar: _avatar,
          );
      if (!mounted) return;
      showSnack(context, 'Profile saved');
      context.pop();
    } on AppFailure catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Something went wrong. Please try again.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final username = ref.watch(sessionProvider).profile?.username ?? '';
    return SubScreen(
      title: 'Edit profile',
      children: [
        CharacterBuilder(
          config: _avatar,
          onChanged: (c) => setState(() => _avatar = c),
        ),
        const SizedBox(height: 12),
        FormError(_error),
        Form(
          key: _form,
          child: Column(
            children: [
              TextFormField(
                controller: _name,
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
                initialValue: '@$username',
                enabled: false,
                decoration: const InputDecoration(
                  labelText: 'Username',
                  helperText: 'Usernames cannot be changed',
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _status,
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
        const SizedBox(height: 24),
        BusyButton(label: 'Save changes', busy: _busy, onPressed: _save),
      ],
    );
  }
}
