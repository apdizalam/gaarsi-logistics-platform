import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../tokens.dart';
import '../typography.dart';

/// Delivery lifecycle (BR-01): PENDING → ASSIGNED → ACCEPTED → PICKED_UP → IN_TRANSIT →
/// DELIVERED, with side exits CANCELLED and FAILED.
enum DeliveryStatus {
  pending('PENDING', 'Pending'),
  assigned('ASSIGNED', 'Assigned'),
  accepted('ACCEPTED', 'Accepted'),
  pickedUp('PICKED_UP', 'Picked up'),
  inTransit('IN_TRANSIT', 'In transit'),
  delivered('DELIVERED', 'Delivered'),
  failed('FAILED', 'Failed'),
  cancelled('CANCELLED', 'Cancelled');

  const DeliveryStatus(this.apiValue, this.label);

  /// The value the API uses.
  final String apiValue;
  final String label;

  static DeliveryStatus fromApi(String value) =>
      values.firstWhere((s) => s.apiValue == value);
}

/// How a pill looks: text colour (always ≥ 4.5:1 on its surface), surface and icon.
class StatusPillStyle {
  const StatusPillStyle(this.foreground, this.background, this.icon);

  final Color foreground;
  final Color background;
  final IconData icon;

  static StatusPillStyle of(DeliveryStatus status) => switch (status) {
    DeliveryStatus.pending => const StatusPillStyle(
      GaarsiColors.slate600,
      GaarsiColors.slate100,
      LucideIcons.clock,
    ),
    DeliveryStatus.assigned => const StatusPillStyle(
      GaarsiColors.infoText,
      GaarsiColors.infoSurface,
      LucideIcons.userCheck,
    ),
    DeliveryStatus.accepted => const StatusPillStyle(
      GaarsiColors.navy,
      GaarsiColors.navySurface,
      LucideIcons.circleCheck,
    ),
    // Active movement uses the brand orange (as a fill); words stay dark for contrast.
    DeliveryStatus.pickedUp => const StatusPillStyle(
      GaarsiColors.orangeText,
      GaarsiColors.orangeSurface,
      LucideIcons.package,
    ),
    DeliveryStatus.inTransit => const StatusPillStyle(
      GaarsiColors.orangeText,
      GaarsiColors.orangeSurface,
      LucideIcons.truck,
    ),
    DeliveryStatus.delivered => const StatusPillStyle(
      GaarsiColors.successText,
      GaarsiColors.successSurface,
      LucideIcons.packageCheck,
    ),
    DeliveryStatus.failed => const StatusPillStyle(
      GaarsiColors.errorText,
      GaarsiColors.errorSurface,
      LucideIcons.circleAlert,
    ),
    DeliveryStatus.cancelled => const StatusPillStyle(
      GaarsiColors.slate600,
      GaarsiColors.slate100,
      LucideIcons.circleX,
    ),
  };
}

/// A delivery status shown as a pill: icon plus word, never colour alone.
class StatusPill extends StatelessWidget {
  const StatusPill(this.status, {super.key});

  final DeliveryStatus status;

  @override
  Widget build(BuildContext context) {
    final style = StatusPillStyle.of(status);
    return Semantics(
      label: 'Status: ${status.label}',
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: style.background,
          borderRadius: BorderRadius.circular(GaarsiRadius.full),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: GaarsiSpacing.sm + GaarsiSpacing.xxs,
            vertical: GaarsiSpacing.xs,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                style.icon,
                size: GaarsiSizes.iconSmall,
                color: style.foreground,
              ),
              const SizedBox(width: GaarsiSpacing.xs),
              Text(
                status.label,
                style: GaarsiTypography.caption.copyWith(
                  color: style.foreground,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
