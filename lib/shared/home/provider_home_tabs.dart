import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_pilot/core/auth/auth_provider.dart';
import 'package:service_pilot/core/constants/app_roles.dart';
import 'package:service_pilot/features/bookings/screens/incoming_booking_screen.dart';
import 'package:service_pilot/features/bookings/screens/provider_service_history_screen.dart';
import 'package:service_pilot/features/bookings/widgets/provider_booking_list.dart';
import 'package:service_pilot/features/quotes/widgets/provider_quote_list.dart';
import 'package:service_pilot/features/services/widgets/provider_offering_list.dart';
import 'package:service_pilot/l10n/l10n.dart';
import 'package:service_pilot/shared/home/home_widgets.dart';
import 'package:service_pilot/shared/widgets/sp_button.dart';
import 'package:service_pilot/shared/widgets/sp_tabs.dart';

/// Home for an independent technician or a company: Jobs, Quotes, Services
/// and Account tabs.
///
/// Jobs and Quotes appear only for accounts that can see the booking inbox,
/// so a suspended account or a company member without the inbox starts on
/// Services.
class ProviderHomeTabs extends ConsumerWidget {
  const ProviderHomeTabs({
    super.key,
    required this.role,
    required this.providerId,
    required this.providerName,
    this.displayName,
    this.companyName,
    this.accountActions = const [],
  });

  final AppRole role;
  final String providerId;
  final String providerName;
  final String? displayName;
  final String? companyName;
  final List<AccountAction> accountActions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final user = ref.watch(currentUserProvider);
    final hasInbox = user != null && user.canViewBookingInbox;
    final header = HomeGreetingHeader(
      role: role,
      displayName: displayName,
      companyName: companyName,
    );

    return SpTabScaffold(
      tabs: [
        if (hasInbox)
          SpTab(
            id: 'jobs',
            icon: Icons.assignment_outlined,
            selectedIcon: Icons.assignment_rounded,
            label: l10n.navJobs,
            builder: (context) => SpTabPage(
              children: [
                header,
                const SizedBox(height: 20),
                SpSecondaryButton(
                  key: const Key('provider_incoming_requests_button'),
                  label: l10n.bookingInboxTitle,
                  icon: Icons.inbox_outlined,
                  wrapLabel: true,
                  onPressed: () => context.push(IncomingBookingScreen.path),
                ),
                const SizedBox(height: 24),
                ProviderBookingList(providerId: providerId),
                const SizedBox(height: 12),
                SpSecondaryButton(
                  key: const Key('provider_view_history_button'),
                  label: l10n.providerHistoryButton,
                  icon: Icons.history_rounded,
                  wrapLabel: true,
                  onPressed: () =>
                      context.push(ProviderServiceHistoryScreen.path),
                ),
              ],
            ),
          ),
        if (hasInbox)
          SpTab(
            id: 'quotes',
            icon: Icons.request_quote_outlined,
            selectedIcon: Icons.request_quote_rounded,
            label: l10n.navQuotes,
            builder: (_) => const SpTabPage(children: [ProviderQuoteList()]),
          ),
        SpTab(
          id: 'services',
          icon: Icons.home_repair_service_outlined,
          selectedIcon: Icons.home_repair_service_rounded,
          label: l10n.navServices,
          builder: (_) => SpTabPage(
            children: [
              if (!hasInbox) ...[header, const SizedBox(height: 24)],
              ProviderOfferingList(
                providerId: providerId,
                providerName: providerName,
              ),
            ],
          ),
        ),
        SpTab(
          id: 'account',
          icon: Icons.person_outline_rounded,
          selectedIcon: Icons.person_rounded,
          label: l10n.navAccount,
          builder: (_) => AccountTab(
            displayName: displayName,
            companyName: companyName,
            actions: accountActions,
          ),
        ),
      ],
    );
  }
}
