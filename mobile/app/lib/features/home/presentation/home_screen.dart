import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/env.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/gaarsi_colors.dart';
import '../../health/data/health_repository.dart';

/// Welcome screen for signed-out users: brand, log in or register, and a backend check.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: GaarsiColors.navy,
            padding: EdgeInsets.fromLTRB(
              24,
              MediaQuery.paddingOf(context).top + 32,
              24,
              32,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Text wordmark only: the logo is not approved yet.
                Text(
                  'GAARSI',
                  style: text.headlineLarge?.copyWith(
                    color: GaarsiColors.white,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Smart Deliveries. Real-Time Tracking.',
                  style: text.titleMedium?.copyWith(color: GaarsiColors.white),
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(16),
            child: _BackendStatusCard(),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FilledButton(
                  key: const Key('welcome-login'),
                  onPressed: () => context.go(Routes.login),
                  child: const Text('Log in'),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  key: const Key('welcome-register'),
                  onPressed: () => context.go(Routes.register),
                  child: const Text('Create a customer account'),
                ),
                const SizedBox(height: 16),
                Text(
                  'Drivers: log in with the account your company gave you.',
                  style: text.bodyMedium?.copyWith(
                    color: GaarsiColors.slate600,
                  ),
                ),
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
    final text = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Backend connection', style: text.titleMedium),
            const SizedBox(height: 4),
            Text(
              Env.apiBaseUrl,
              style: text.bodySmall?.copyWith(color: GaarsiColors.slate600),
            ),
            const SizedBox(height: 16),
            health.when(
              loading: () => const Row(
                children: [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  SizedBox(width: 12),
                  Text('Checking...'),
                ],
              ),
              data: (h) => _StatusRow(
                icon: h.isOk ? Icons.check_circle : Icons.error,
                color: h.isOk ? GaarsiColors.success : GaarsiColors.error,
                label: h.isOk
                    ? 'Connected - API v${h.version}'
                    : 'API reported "${h.status}"',
              ),
              error: (_, _) => const _StatusRow(
                icon: Icons.cloud_off,
                color: GaarsiColors.error,
                label: 'Backend not reachable',
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: health.isLoading
                  ? null
                  : () => ref.invalidate(apiHealthProvider),
              child: const Text('Check again'),
            ),
          ],
        ),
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
        Icon(icon, color: color),
        const SizedBox(width: 12),
        Expanded(child: Text(label)),
      ],
    );
  }
}
