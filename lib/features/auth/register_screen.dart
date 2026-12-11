import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../app/session.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/offline_banner.dart';
import '../../core/utils/validators.dart';
import '../../domain/models/auth_user.dart';
import 'auth_widgets.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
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

  void _submit() {
    if (!_form.currentState!.validate()) return;
    _run(
      () => ref
          .read(authRepositoryProvider)
          .signUp(email: _email.text, password: _password.text),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Join HUSS',
      subtitle: 'One account, one code, endless noise.',
      children: [
        FormError(_error),
        Form(
          key: _form,
          child: Column(
            children: [
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                validator: Validators.email,
                autocorrect: false,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
              const SizedBox(height: 14),
              PasswordField(
                controller: _password,
                label: 'Password',
                autofillHints: const [AutofillHints.newPassword],
                validator: Validators.password,
              ),
              const SizedBox(height: 14),
              PasswordField(
                controller: _confirm,
                label: 'Confirm password',
                textInputAction: TextInputAction.done,
                validator: (v) => Validators.confirmPassword(v, _password.text),
                onSubmitted: _submit,
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'At least 8 characters, with letters and numbers.',
          style: TextStyle(color: AppColors.textMuted, fontSize: 13),
        ),
        const SizedBox(height: 20),
        BusyButton(label: 'Create account', busy: _busy, onPressed: _submit),
        const OrDivider(),
        OutlinedButton.icon(
          onPressed: _busy || !isOnline(ref)
              ? null
              : () => _run(ref.read(authRepositoryProvider).signInWithGoogle),
          icon: const Icon(Icons.login_rounded),
          label: const Text('Continue with Google'),
        ),
        const SizedBox(height: 16),
        Text(
          'By continuing you agree to the Terms of Service and Privacy Policy.',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.textMuted, fontSize: 12),
        ),
        const SizedBox(height: 8),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              'Already have an account?',
              style: TextStyle(color: AppColors.textMuted),
            ),
            TextButton(
              onPressed: _busy
                  ? null
                  : () => context.pushReplacement(Routes.signIn),
              child: const Text('Sign in'),
            ),
          ],
        ),
      ],
    );
  }
}
