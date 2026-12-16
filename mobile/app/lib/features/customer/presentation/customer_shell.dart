import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/design_system.dart';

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
      bottomNavigationBar: GaarsiBottomNav(
        selectedIndex: _tab,
        onSelected: (i) => setState(() => _tab = i),
        items: const [
          GaarsiNavItem(icon: LucideIcons.house, label: 'Home'),
          GaarsiNavItem(icon: LucideIcons.package, label: 'Deliveries'),
          GaarsiNavItem(icon: LucideIcons.user, label: 'Profile'),
        ],
      ),
    );
  }
}
