import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/design_system.dart';
import '../../../core/l10n/l10n.dart';
import '../domain/delivery_draft.dart';
import 'new_delivery_screen.dart' show sizeLabel;

/// Everything the customer entered, to check before sending. The fee (FR-CUS-02) and sending
/// the request come with the backend delivery tasks; until then this screen says so.
class ReviewScreen extends StatelessWidget {
  const ReviewScreen({super.key, required this.draft});

  final DeliveryDraft draft;

  String _place(AppLocalizations l10n, PlaceChoice p) => [
    if (p.savedPlace != null)
      p.savedPlace!.label
    else if (p.point != null)
      l10n.pinOnMap,
    if (p.landmark.trim().isNotEmpty) p.landmark.trim(),
  ].join(' · ');

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final d = draft;
    final rows = <(IconData, String, String)>[
      (LucideIcons.building2, l10n.reviewCompany, d.company?.name ?? ''),
      (LucideIcons.mapPin, l10n.pickup, _place(l10n, d.pickup)),
      (LucideIcons.flag, l10n.destination, _place(l10n, d.dropoff)),
      (
        LucideIcons.user,
        l10n.reviewRecipient,
        '${d.recipientName.trim()} · ${d.recipientPhone.trim()}',
      ),
      (
        LucideIcons.package,
        l10n.reviewParcel,
        [
          d.parcelDescription.trim(),
          if (d.size != null) sizeLabel(l10n, d.size!),
        ].join(' · '),
      ),
      if (d.notes.trim().isNotEmpty)
        (LucideIcons.notebookPen, l10n.reviewNotes, d.notes.trim()),
    ];
    return Scaffold(
      key: const Key('delivery-review'),
      appBar: AppBar(title: Text(l10n.reviewTitle)),
      body: ListView(
        padding: const EdgeInsets.all(GaarsiSpacing.lg),
        children: [
          GaarsiCard(
            child: Column(
              children: [
                for (final (i, (icon, label, value)) in rows.indexed) ...[
                  if (i > 0) const Divider(height: GaarsiSpacing.xl),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(icon, color: GaarsiColors.slate500),
                      const SizedBox(width: GaarsiSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              label,
                              style: GaarsiTypography.caption.copyWith(
                                color: GaarsiColors.slate600,
                              ),
                            ),
                            Text(value, style: GaarsiTypography.bodyMedium),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: GaarsiSpacing.lg),
          DecoratedBox(
            decoration: BoxDecoration(
              color: GaarsiColors.infoSurface,
              borderRadius: BorderRadius.circular(GaarsiRadius.md),
            ),
            child: Padding(
              padding: const EdgeInsets.all(GaarsiSpacing.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(LucideIcons.info, color: GaarsiColors.infoText),
                  const SizedBox(width: GaarsiSpacing.sm),
                  Expanded(
                    child: Text(
                      l10n.reviewNextUpdate,
                      key: const Key('review-next-update'),
                      style: GaarsiTypography.bodySmall.copyWith(
                        color: GaarsiColors.infoText,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: GaarsiSpacing.lg),
          GaarsiButton(
            key: const Key('review-edit'),
            label: l10n.editRequest,
            icon: LucideIcons.pencil,
            variant: GaarsiButtonVariant.secondary,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}
