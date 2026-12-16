import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/application/auth_controller.dart';
import '../../auth/presentation/widgets/profile_panel.dart';

/// The driver's own shell: Assignments and Profile (with their company).
class DriverShell extends ConsumerStatefulWidget {
  const DriverShell({super.key});

  @override
  ConsumerState<DriverShell> createState() => _DriverShellState();
}

class _DriverShellState extends ConsumerState<DriverShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    final companies = auth is SignedIn
        ? auth.user.memberships
              .where((m) => m.role == 'DRIVER')
              .map((m) => m.companyName)
              .join(', ')
        : '';
    final body = switch (_tab) {
      0 => const ComingSoon(
        'Go online and receive delivery assignments here (coming soon).',
      ),
      _ => ProfilePanel(
        extra: [const SizedBox(height: 16), Text('Driver for $companies')],
      ),
    };
    return Scaffold(
      key: const Key('driver-shell'),
      appBar: AppBar(title: const Text('GAARSI Driver')),
      body: body,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.local_shipping_outlined),
            label: 'Assignments',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
