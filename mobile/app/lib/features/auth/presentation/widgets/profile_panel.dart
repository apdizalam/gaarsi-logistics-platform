import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/auth_controller.dart';

/// The signed-in user's name, phone and a log-out button, shared by both shells.
class ProfilePanel extends ConsumerWidget {
  const ProfilePanel({super.key, this.extra = const []});

  final List<Widget> extra;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    if (auth is! SignedIn) return const SizedBox.shrink();
    final text = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(auth.user.fullName, style: text.headlineSmall),
        const SizedBox(height: 4),
        Text(auth.user.phone, style: text.bodyMedium),
        ...extra,
        const SizedBox(height: 32),
        OutlinedButton(
          key: const Key('profile-logout'),
          onPressed: () => ref.read(authControllerProvider.notifier).signOut(),
          child: const Text('Log out'),
        ),
      ],
    );
  }
}

/// A placeholder tab for features that arrive in later tasks.
class ComingSoon extends StatelessWidget {
  const ComingSoon(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Text(label, textAlign: TextAlign.center),
    ),
  );
}
