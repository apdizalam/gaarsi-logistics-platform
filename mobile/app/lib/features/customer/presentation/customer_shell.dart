import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/design_system.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/l10n/language_switch.dart';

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
    final l10n = context.l10n;
    final body = switch (_tab) {
      0 => ComingSoon(l10n.customerHomeSoon),
      1 => ComingSoon(l10n.customerHistorySoon),
      _ => const ProfilePanel(),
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
          GaarsiNavItem(icon: LucideIcons.house, label: l10n.navHome),
          GaarsiNavItem(icon: LucideIcons.package, label: l10n.navDeliveries),
          GaarsiNavItem(icon: LucideIcons.user, label: l10n.navProfile),
        ],
      ),
    );
  }
}
