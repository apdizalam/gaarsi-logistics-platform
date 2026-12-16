import 'package:material_ui/material_ui.dart';

import '../../auth/presentation/widgets/profile_panel.dart';

/// The customer's own shell: Home, Deliveries and Profile.
class CustomerShell extends StatefulWidget {
  const CustomerShell({super.key});

  @override
  State<CustomerShell> createState() => _CustomerShellState();
}

class _CustomerShellState extends State<CustomerShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final body = switch (_tab) {
      0 => const ComingSoon('Create and track deliveries here (coming soon).'),
      1 => const ComingSoon('Your delivery history will appear here.'),
      _ => const ProfilePanel(),
    };
    return Scaffold(
      key: const Key('customer-shell'),
      appBar: AppBar(title: const Text('GAARSI')),
      body: body,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            label: 'Deliveries',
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
