import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/auth_controller.dart';
import 'widgets/auth_form.dart';

/// FR-AUTH-03: a driver's first login. Nothing else opens until the temporary password is replaced.
class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  ConsumerState<ChangePasswordScreen> createState() =>
      _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final _form = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(authControllerProvider.notifier)
          .changePassword(_current.text, _next.text);
    } catch (e) {
      if (mounted) setState(() => _error = messageFor(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthFormScaffold(
      title: 'Set your own password',
      subtitle:
          'You signed in with a temporary password from your company. '
          'Choose a new one to continue.',
      children: [
        Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                key: const Key('change-current'),
                controller: _current,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Temporary password',
                ),
                validator: requireText,
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('change-new'),
                controller: _next,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'New password'),
                validator: requirePassword,
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('change-confirm'),
                controller: _confirm,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Repeat new password',
                ),
                validator: (v) =>
                    v == _next.text ? null : 'Passwords do not match',
              ),
              const SizedBox(height: 24),
              FormErrorText(_error),
              FilledButton(
                key: const Key('change-submit'),
                onPressed: _busy ? null : _submit,
                child: Text(_busy ? 'Saving...' : 'Save and continue'),
              ),
              TextButton(
                onPressed: () =>
                    ref.read(authControllerProvider.notifier).signOut(),
                child: const Text('Log out'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
