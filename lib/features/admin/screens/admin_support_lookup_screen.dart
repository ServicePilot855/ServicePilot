import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_pilot/features/admin/providers/admin_provider_approval_provider.dart';
import 'package:service_pilot/features/admin/services/admin_support_lookup_service.dart';
import 'package:service_pilot/features/auth/models/user_model.dart';
import 'package:service_pilot/l10n/l10n.dart';
import 'package:service_pilot/shared/widgets/sp_button.dart';
import 'package:service_pilot/shared/widgets/sp_layout.dart';
import 'package:service_pilot/shared/widgets/sp_text_field.dart';

class AdminSupportLookupScreen extends ConsumerWidget {
  const AdminSupportLookupScreen.account({super.key}) : _booking = false;
  const AdminSupportLookupScreen.booking({super.key}) : _booking = true;

  static const accountPath = '/admin/accounts/lookup';
  static const bookingPath = '/admin/bookings/lookup';

  final bool _booking;

  static void _back(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/home/admin');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final actor = ref.watch(activeAdminActorProvider);
    final title =
        _booking ? l10n.adminBookingLookupTitle : l10n.adminAccountLookupTitle;
    final denied = _booking
        ? l10n.adminBookingLookupDenied
        : l10n.adminAccountLookupDenied;
    if (actor == null || !actor.isAdmin || !actor.isActive) {
      return SpFlowPage(
        title: title,
        onBack: () => _back(context),
        children: [
          SpStatusHero(
            icon: Icons.lock_outline_rounded,
            title: l10n.adminAccessDeniedTitle,
            message: denied,
            tone: SpTone.danger,
          ),
        ],
      );
    }
    return _LookupForm(
      key: ValueKey((actor.id, _booking)),
      actor: actor,
      booking: _booking,
      title: title,
      denied: denied,
    );
  }
}

class _LookupForm extends ConsumerStatefulWidget {
  const _LookupForm({
    super.key,
    required this.actor,
    required this.booking,
    required this.title,
    required this.denied,
  });

  final UserModel actor;
  final bool booking;
  final String title;
  final String denied;

  @override
  ConsumerState<_LookupForm> createState() => _LookupFormState();
}

class _LookupFormState extends ConsumerState<_LookupForm> {
  final _formKey = GlobalKey<FormState>();
  final _id = TextEditingController();
  AsyncValue<AdminSupportSummary?>? _lookup;

  @override
  void dispose() {
    _id.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    if (_lookup?.isLoading == true || !_formKey.currentState!.validate()) {
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _lookup = const AsyncLoading());
    final service = ref.read(adminSupportLookupServiceProvider);
    final result = await AsyncValue.guard<AdminSupportSummary?>(
      () => widget.booking
          ? service.lookupBooking(_id.text, actor: widget.actor)
          : service.lookupAccount(_id.text, actor: widget.actor),
    );
    if (mounted) setState(() => _lookup = result);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final loading = _lookup?.isLoading == true;
    final booking = widget.booking;

    return Form(
      key: _formKey,
      child: SpFlowPage(
        title: widget.title,
        onBack: () => AdminSupportLookupScreen._back(context),
        bottom: SpPrimaryButton(
          label: l10n.adminAccountLookupSearch,
          onPressed: loading ? null : _search,
          isLoading: loading,
          wrapLabel: true,
        ),
        children: [
          SpPageHeader(title: widget.title),
          const SizedBox(height: 24),
          SpTextField(
            key: booking
                ? const Key('admin_booking_id')
                : const Key('admin_account_id'),
            label: booking
                ? l10n.bookingSummaryReference
                : l10n.adminAccountLookupId,
            hint: l10n.adminAccountLookupIdHint,
            controller: _id,
            prefixIcon:
                booking ? Icons.event_note_outlined : Icons.badge_outlined,
            textInputAction: TextInputAction.search,
            readOnly: loading,
            onFieldSubmitted: (_) => _search(),
            onChanged: (_) {
              if (_lookup != null) setState(() => _lookup = null);
            },
            validator: (value) =>
                AdminSupportLookupService.isValidId(value ?? '')
                    ? null
                    : booking
                        ? l10n.adminBookingLookupInvalid
                        : l10n.adminAccountLookupInvalid,
          ),
          if (_lookup case final result?) ...[
            const SizedBox(height: 24),
            Semantics(
              liveRegion: true,
              child: result.when(
                loading: () => const SizedBox.shrink(),
                error: (error, _) => SpNotice(
                  icon: Icons.error_outline_rounded,
                  message: error is FirebaseException &&
                          error.code == 'permission-denied'
                      ? widget.denied
                      : booking
                          ? l10n.adminBookingLookupError
                          : l10n.adminAccountLookupError,
                  tone: SpTone.danger,
                ),
                data: (summary) => switch (summary) {
                  null => SpNotice(
                      icon: Icons.search_off_rounded,
                      message: booking
                          ? l10n.adminBookingLookupEmpty
                          : l10n.adminAccountLookupEmpty,
                      tone: SpTone.neutral,
                    ),
                  AdminAccountSummary() => _AccountSummary(summary: summary),
                  AdminBookingSummary() => _BookingSummary(summary: summary),
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _BookingSummary extends StatelessWidget {
  const _BookingSummary({required this.summary});

  final AdminBookingSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final status = switch (summary.status.trim().toLowerCase()) {
      'pending' => l10n.bookingStatusPending,
      'confirmed' => l10n.bookingStatusConfirmed,
      'assigned' => l10n.bookingStatusAssigned,
      'in_progress' ||
      'inprogress' ||
      'in progress' =>
        l10n.bookingStatusInProgress,
      'completed' => l10n.bookingStatusCompleted,
      'cancelled' || 'canceled' => l10n.bookingStatusCancelled,
      'declined' || 'rejected' => l10n.bookingStatusDeclined,
      _ => l10n.adminAccountLookupUnknown,
    };
    return SpFormSection(
      title: l10n.adminBookingLookupResult,
      children: [
        Text(l10n.bookingSummaryReference),
        SelectableText(summary.id),
        const SizedBox(height: 8),
        Text(l10n.adminBookingLookupProvider),
        Text(summary.provider),
        const SizedBox(height: 8),
        Text(l10n.adminBookingLookupStatus),
        Text(status),
      ],
    );
  }
}

class _AccountSummary extends StatelessWidget {
  const _AccountSummary({required this.summary});

  final AdminAccountSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final role = switch (summary.role) {
      'homeowner' => l10n.roleHomeowner,
      'independent_provider' ||
      'independentProvider' =>
        l10n.roleIndependentProvider,
      'company' => l10n.roleCompany,
      'company_technician' || 'companyTechnician' => l10n.roleCompanyTechnician,
      'admin' => l10n.roleAdmin,
      _ => l10n.adminAccountLookupUnknown,
    };
    final status = switch (summary.status) {
      'active' => l10n.adminAccountStatusActive,
      'pending_verification' => l10n.adminPendingBadge,
      'suspended' => l10n.adminAccountStatusSuspended,
      _ => l10n.adminAccountLookupUnknown,
    };
    return SpFormSection(
      title: l10n.adminAccountLookupResult,
      children: [
        Text(l10n.adminAccountLookupRole(role)),
        const SizedBox(height: 8),
        Text(l10n.adminAccountLookupStatus(status)),
      ],
    );
  }
}
