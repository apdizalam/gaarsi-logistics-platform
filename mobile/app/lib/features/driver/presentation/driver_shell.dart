import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/design_system.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/l10n/language_switch.dart';
import '../../profile/presentation/profile_screen.dart';
import '../../history/data/history_repository.dart';
import '../../history/presentation/history_screen.dart';
import 'driver_home_screen.dart';

/// The driver's own shell: Jobs (home), History and Profile.
class DriverShell extends StatefulWidget {
  const DriverShell({super.key});

  @override
  State<DriverShell> createState() => _DriverShellState();
}

class _DriverShellState extends State<DriverShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final body = switch (_tab) {
      0 => const DriverHomeScreen(),
      1 => const HistoryScreen(role: HistoryRole.driver),
      _ => const ProfileScreen(driver: true),
    };
    return Scaffold(
      key: const Key('driver-shell'),
      appBar: AppBar(
        title: Text(l10n.driverAppBar),
        actions: const [LanguageMenuButton()],
      ),
      body: body,
      bottomNavigationBar: GaarsiBottomNav(
        selectedIndex: _tab,
        onSelected: (i) => setState(() => _tab = i),
        items: [
          GaarsiNavItem(
            key: const Key('nav-jobs'),
            icon: LucideIcons.truck,
            label: l10n.navAssignments,
          ),
          GaarsiNavItem(
            key: const Key('nav-history'),
            icon: LucideIcons.history,
            label: l10n.navHistory,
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
