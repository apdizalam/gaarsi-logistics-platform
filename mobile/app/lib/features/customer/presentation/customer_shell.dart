import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/design_system.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/l10n/language_switch.dart';

import '../../profile/presentation/profile_screen.dart';
import '../../history/data/history_repository.dart';
import '../../history/presentation/history_screen.dart';
import 'customer_home_screen.dart';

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
    final l10n = context.l10n;
    final body = switch (_tab) {
      0 => const CustomerHomeScreen(),
      1 => const HistoryScreen(role: HistoryRole.customer),
      _ => const ProfileScreen(),
    };
    return Scaffold(
      key: const Key('customer-shell'),
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: const [LanguageMenuButton()],
      ),
      body: body,
      bottomNavigationBar: GaarsiBottomNav(
        selectedIndex: _tab,
        onSelected: (i) => setState(() => _tab = i),
        items: [
          GaarsiNavItem(
            key: const Key('nav-home'),
            icon: LucideIcons.house,
            label: l10n.navHome,
          ),
          GaarsiNavItem(
            key: const Key('nav-deliveries'),
            icon: LucideIcons.package,
            label: l10n.navDeliveries,
          ),
          GaarsiNavItem(
            key: const Key('nav-profile'),
            icon: LucideIcons.user,
            label: l10n.navProfile,
          ),
        ],
      ),
    );
  }
}
