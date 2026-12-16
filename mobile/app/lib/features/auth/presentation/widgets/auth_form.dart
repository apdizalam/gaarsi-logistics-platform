import 'package:material_ui/material_ui.dart';

import '../../../../core/design/design_system.dart';
import '../../domain/auth_models.dart';

/// Shared layout for the sign-in, register and change-password screens.
class AuthFormScaffold extends StatelessWidget {
  const AuthFormScaffold({
    super.key,
    required this.title,
    this.subtitle,
    required this.children,
  });

  final String title;
  final String? subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('GAARSI')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(GaarsiSpacing.xl),
          children: [
            Text(title, style: text.headlineSmall),
            if (subtitle != null) ...[
              const SizedBox(height: GaarsiSpacing.sm),
              Text(
                subtitle!,
                style: text.bodyMedium?.copyWith(color: GaarsiColors.slate600),
              ),
            ],
            const SizedBox(height: GaarsiSpacing.xl),
            ...children,
          ],
        ),
      ),
    );
  }
}

/// The server's message, shown under a form.
class FormErrorText extends StatelessWidget {
  const FormErrorText(this.message, {super.key});

  final String? message;

  @override
  Widget build(BuildContext context) {
    if (message == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: GaarsiSpacing.lg),
      child: Text(
        message!,
        key: const Key('form-error'),
        style: GaarsiTypography.bodySmall.copyWith(
          color: GaarsiColors.errorText,
        ),
      ),
    );
  }
}

/// Turns any failure into a sentence for the user.
String messageFor(Object error) => error is ApiException
    ? error.message
    : 'Something went wrong. Please try again.';

String? requirePassword(String? value) =>
    (value ?? '').length < 8 ? 'At least 8 characters' : null;

String? requireText(String? value) =>
    (value ?? '').trim().isEmpty ? 'Required' : null;
