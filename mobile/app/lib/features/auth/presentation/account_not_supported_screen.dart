import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/design_system.dart';
import '../application/auth_controller.dart';
import 'widgets/auth_form.dart';

/// Company admins, staff and Super Admins work in the web dashboards, not in this app.
class AccountNotSupportedScreen extends ConsumerWidget {
  const AccountNotSupportedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AuthFormScaffold(
      title: 'Use the GAARSI web dashboard',
      subtitle:
          'This app is for customers and drivers. Company and platform '
          'accounts sign in to the GAARSI web dashboard instead.',
      children: [
        GaarsiButton(
          key: const Key('not-supported-logout'),
          label: 'Log out',
          variant: GaarsiButtonVariant.secondary,
          onPressed: () => ref.read(authControllerProvider.notifier).signOut(),
        ),
      ],
    );
  }
}
