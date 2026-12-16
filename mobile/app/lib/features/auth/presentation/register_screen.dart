import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/routes.dart';
import '../../../core/design/design_system.dart';
import '../application/auth_controller.dart';
import 'widgets/auth_form.dart';

/// Customer self-registration. Drivers get their accounts from their company.
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _password.dispose();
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
          .register(_name.text.trim(), _phone.text.trim(), _password.text);
    } catch (e) {
      if (mounted) setState(() => _error = messageFor(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthFormScaffold(
      title: 'Create your account',
      subtitle: 'Driver? Your company creates your account; use Log in.',
      children: [
        Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GaarsiTextField(
                key: const Key('register-name'),
                controller: _name,
                label: 'Full name',
                validator: requireText,
              ),
              const SizedBox(height: GaarsiSpacing.lg),
              GaarsiTextField(
                key: const Key('register-phone'),
                controller: _phone,
                keyboardType: TextInputType.phone,
                label: 'Phone number',
                validator: requireText,
              ),
              const SizedBox(height: GaarsiSpacing.lg),
              GaarsiTextField(
                key: const Key('register-password'),
                controller: _password,
                password: true,
                label: 'Password',
                validator: requirePassword,
              ),
              const SizedBox(height: GaarsiSpacing.xl),
              FormErrorText(_error),
              GaarsiButton(
                key: const Key('register-submit'),
                label: 'Create account',
                loading: _busy,
                onPressed: _submit,
              ),
              const SizedBox(height: GaarsiSpacing.sm),
              TextButton(
                onPressed: () => context.go(Routes.login),
                child: const Text('Already have an account? Log in'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
