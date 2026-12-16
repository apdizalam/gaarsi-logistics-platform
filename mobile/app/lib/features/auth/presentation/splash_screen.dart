import 'package:material_ui/material_ui.dart';

import '../../../core/theme/gaarsi_colors.dart';

/// Shown while the app checks for a saved session.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GaarsiColors.navy,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Text wordmark only: the logo is not approved yet.
            Text(
              'GAARSI',
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                color: GaarsiColors.white,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 24),
            const CircularProgressIndicator(color: GaarsiColors.orange),
          ],
        ),
      ),
    );
  }
}
