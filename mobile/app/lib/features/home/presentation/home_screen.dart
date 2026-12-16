import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/env.dart';
import '../../../core/design/design_system.dart';
import '../../../core/router/routes.dart';
import '../../health/data/health_repository.dart';

/// Welcome screen for signed-out users: brand, log in or register, and a backend check.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          ColoredBox(
            color: GaarsiColors.navy,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                GaarsiSpacing.xl,
                MediaQuery.paddingOf(context).top + GaarsiSpacing.xxl,
                GaarsiSpacing.xl,
                GaarsiSpacing.xxl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const GaarsiWordmark(onDark: true, size: 32),
                  const SizedBox(height: GaarsiSpacing.sm),
                  Text(
                    'Smart Deliveries. Real-Time Tracking.',
                    style: GaarsiTypography.h4.copyWith(
                      color: GaarsiColors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(GaarsiSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GaarsiButton(
                  key: const Key('welcome-login'),
                  label: 'Log in',
                  onPressed: () => context.go(Routes.login),
                ),
                const SizedBox(height: GaarsiSpacing.sm),
                GaarsiButton(
                  key: const Key('welcome-register'),
                  label: 'Create a customer account',
                  variant: GaarsiButtonVariant.secondary,
                  onPressed: () => context.go(Routes.register),
                ),
                const SizedBox(height: GaarsiSpacing.lg),
                Text(
                  'Drivers: log in with the account your company gave you.',
                  style: GaarsiTypography.bodyMedium.copyWith(
                    color: GaarsiColors.slate600,
                  ),
                ),
                const SizedBox(height: GaarsiSpacing.xl),
                const _BackendStatusCard(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BackendStatusCard extends ConsumerWidget {
  const _BackendStatusCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final health = ref.watch(apiHealthProvider);

    return GaarsiCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Backend connection', style: GaarsiTypography.h4),
          const SizedBox(height: GaarsiSpacing.xs),
          Text(
            Env.apiBaseUrl,
            style: GaarsiTypography.bodySmall.copyWith(
              color: GaarsiColors.slate600,
            ),
          ),
          const SizedBox(height: GaarsiSpacing.lg),
          health.when(
            loading: () => const Row(
              children: [
                SizedBox.square(
                  dimension: GaarsiSizes.iconMedium,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                SizedBox(width: GaarsiSpacing.md),
                Text('Checking...'),
              ],
            ),
            data: (h) => _StatusRow(
              icon: h.isOk ? LucideIcons.circleCheck : LucideIcons.circleAlert,
              color: h.isOk ? GaarsiColors.successText : GaarsiColors.errorText,
              label: h.isOk
                  ? 'Connected - API v${h.version}'
                  : 'API reported "${h.status}"',
            ),
            error: (_, _) => const _StatusRow(
              icon: LucideIcons.cloudOff,
              color: GaarsiColors.errorText,
              label: 'Backend not reachable',
            ),
          ),
          const SizedBox(height: GaarsiSpacing.lg),
          GaarsiButton(
            label: 'Check again',
            icon: LucideIcons.refreshCw,
            variant: GaarsiButtonVariant.secondary,
            onPressed: health.isLoading
                ? null
                : () => ref.invalidate(apiHealthProvider),
          ),
        ],
      ),
    );
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({
    required this.icon,
    required this.color,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: color, size: GaarsiSizes.iconLarge),
        const SizedBox(width: GaarsiSpacing.md),
        Expanded(child: Text(label)),
      ],
    );
  }
}
