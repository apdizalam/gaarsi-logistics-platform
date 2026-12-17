import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/design_system.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/l10n/language_switch.dart';
import '../../auth/application/auth_controller.dart';
import '../../auth/presentation/widgets/profile_panel.dart';
import 'driver_home_screen.dart';

/// The driver's own shell: Jobs (home) and Profile (with their company).
class DriverShell extends ConsumerStatefulWidget {
  const DriverShell({super.key});

  @override
  ConsumerState<DriverShell> createState() => _DriverShellState();
}

class _DriverShellState extends ConsumerState<DriverShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final auth = ref.watch(authControllerProvider);
    final companies = auth is SignedIn
        ? auth.user.memberships
              .where((m) => m.role == 'DRIVER')
              .map((m) => m.companyName)
              .join(', ')
        : '';
    final body = switch (_tab) {
      0 => const DriverHomeScreen(),
      _ => ProfilePanel(
        extra: [
          const SizedBox(height: GaarsiSpacing.lg),
          Text(l10n.driverFor(companies)),
        ],
      ),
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
            key: const Key('nav-profile'),
            icon: LucideIcons.user,
            label: l10n.navProfile,
          ),
        ],
      ),
    );
  }
}
