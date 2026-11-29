import 'package:flutter/material.dart';
import 'package:service_pilot/core/theme/app_theme.dart';
import 'package:service_pilot/l10n/l10n.dart';
import 'package:service_pilot/shared/widgets/sp_button.dart';
import 'package:service_pilot/shared/widgets/sp_layout.dart';

/// Confirms withdrawing or republishing a listing (OFFER-4 / SCRUM-79).
///
/// Returns `true` when the provider confirms.
class OfferingAvailabilityDialog extends StatelessWidget {
  const OfferingAvailabilityDialog({super.key, required this.withdrawing});

  /// `true` to withdraw a live listing, `false` to republish it.
  final bool withdrawing;

  static Future<bool?> show(
    BuildContext context, {
    required bool withdrawing,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (_) => OfferingAvailabilityDialog(withdrawing: withdrawing),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tone = withdrawing ? SpTone.waiting : SpTone.brand;

    return AlertDialog(
      key: Key(
        withdrawing
            ? 'withdraw_offering_dialog'
            : 'republish_offering_dialog',
      ),
      backgroundColor: AppTheme.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusCard),
        side: const BorderSide(color: AppTheme.border),
      ),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: tone.background,
              borderRadius: BorderRadius.circular(AppTheme.radiusControl),
            ),
            child: Icon(
              withdrawing
                  ? Icons.visibility_off_rounded
                  : Icons.publish_rounded,
              color: tone.foreground,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              withdrawing
                  ? l10n.offeringWithdrawDialogTitle
                  : l10n.offeringRepublishDialogTitle,
              style: AppTheme.display(size: 18),
            ),
          ),
        ],
      ),
      content: Text(
        withdrawing
            ? l10n.offeringWithdrawDialogBody
            : l10n.offeringRepublishDialogBody,
        style: AppTheme.text(
          size: 14.5,
          color: AppTheme.textBody,
          height: 1.5,
        ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      actions: [
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SpPrimaryButton(
              key: Key(
                withdrawing
                    ? 'withdraw_offering_confirm_button'
                    : 'republish_offering_confirm_button',
              ),
              label: withdrawing
                  ? l10n.offeringWithdrawConfirm
                  : l10n.offeringRepublishConfirm,
              wrapLabel: true,
              onPressed: () => Navigator.of(context).pop(true),
            ),
            const SizedBox(height: 10),
            SpSecondaryButton(
              key: const Key('offering_availability_keep_button'),
              label: withdrawing
                  ? l10n.offeringWithdrawKeep
                  : l10n.offeringRepublishKeep,
              wrapLabel: true,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ],
    );
  }
}
