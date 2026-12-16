import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/design/design_system.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/l10n/language_switch.dart';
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
      padding: const EdgeInsets.all(GaarsiSpacing.xl),
      children: [
        Text(auth.user.fullName, style: text.headlineSmall),
        const SizedBox(height: GaarsiSpacing.xs),
        Text(auth.user.phone, style: text.bodyMedium),
        ...extra,
        const SizedBox(height: GaarsiSpacing.xl),
        Text(context.l10n.languageLabel, style: GaarsiTypography.label),
        const SizedBox(height: GaarsiSpacing.sm),
        const LanguageSwitch(),
        const SizedBox(height: GaarsiSpacing.xxl),
        GaarsiButton(
          key: const Key('profile-logout'),
          label: context.l10n.logOut,
          icon: LucideIcons.logOut,
          variant: GaarsiButtonVariant.secondary,
          onPressed: () => ref.read(authControllerProvider.notifier).signOut(),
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
      padding: const EdgeInsets.all(GaarsiSpacing.xl),
      child: Text(label, textAlign: TextAlign.center),
    ),
  );
}
