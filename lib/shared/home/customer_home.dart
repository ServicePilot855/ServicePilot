import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_pilot/core/auth/auth_provider.dart';
import 'package:service_pilot/core/theme/app_theme.dart';
import 'package:service_pilot/features/bookings/models/booking_model.dart';
import 'package:service_pilot/features/bookings/providers/booking_provider.dart';
import 'package:service_pilot/features/quotes/models/quote_request_model.dart';
import 'package:service_pilot/features/quotes/providers/quote_provider.dart';
import 'package:service_pilot/features/quotes/services/quote_service.dart';
import 'package:service_pilot/features/quotes/widgets/quote_status_badge.dart';
import 'package:service_pilot/features/services/providers/category_provider.dart';
import 'package:service_pilot/features/services/widgets/category_tile.dart';
import 'package:service_pilot/features/services/widgets/home_service_row.dart';
import 'package:service_pilot/l10n/l10n.dart';
import 'package:service_pilot/shared/widgets/sp_brand.dart';
import 'package:service_pilot/shared/widgets/sp_button.dart';
import 'package:service_pilot/shared/home/home_widgets.dart';
import 'package:service_pilot/shared/widgets/sp_layout.dart';
import 'package:service_pilot/shared/widgets/sp_tabs.dart';
import 'package:service_pilot/shared/widgets/status_badge.dart';

/// Customer home: Home (service categories), Bookings, Quotes and Account
/// tabs behind a bottom navigation bar.
///
/// Features service categories discovery (US-09 / SCRUM-41) and direct
/// navigation to provider selection.
class CustomerHome extends StatelessWidget {
  const CustomerHome({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SpTabScaffold(
      backgroundColor: AppTheme.browseBackground,
      tabs: [
        SpTab(
          id: 'home',
          icon: Icons.home_outlined,
          selectedIcon: Icons.home_rounded,
          label: l10n.navHome,
          builder: (_) => const _DiscoverTab(),
        ),
        SpTab(
          id: 'bookings',
          icon: Icons.event_note_outlined,
          selectedIcon: Icons.event_note_rounded,
          label: l10n.navBookings,
          builder: (_) => const _BookingsTab(),
        ),
        SpTab(
          id: 'quotes',
          icon: Icons.request_quote_outlined,
          selectedIcon: Icons.request_quote_rounded,
          label: l10n.navQuotes,
          builder: (_) => const _QuotesTab(),
        ),
        SpTab(
          id: 'account',
          icon: Icons.person_outline_rounded,
          selectedIcon: Icons.person_rounded,
          label: l10n.navAccount,
          builder: (_) => const AccountTab(),
        ),
      ],
    );
  }
}

/// Home tab: greeting, the browse action and the service categories.
class _DiscoverTab extends ConsumerWidget {
  const _DiscoverTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final user = ref.watch(currentUserProvider);
    final name = user?.fullName ?? l10n.homeFallbackName;
    final firstName = name.trim().split(RegExp(r'\s+')).first;
    final categoriesAsync = ref.watch(categoriesListProvider);

    return SpTabPage(
      gutter: AppTheme.gutter,
      children: [
        Row(
          children: [
            const SpLogoMark(size: 34),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.appName,
                    style: AppTheme.display(
                      size: 18,
                      color: AppTheme.browseInk,
                    ),
                  ),
                  Text(
                    l10n.discoveryLocation,
                    style: AppTheme.text(
                      color: AppTheme.browseSecondary,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Semantics(
          header: true,
          child: Text(
            l10n.homeGreeting(firstName),
            style: AppTheme.display(
              size: 26,
              color: AppTheme.browseInk,
              height: 1.5,
            ),
          ),
        ),
        Text(
          l10n.discoveryHomePrompt,
          style: AppTheme.text(
            size: 15,
            color: AppTheme.browseSecondary,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          l10n.discoveryHomeCategories,
          style: AppTheme.display(size: 18, color: AppTheme.browseInk),
        ),
        const SizedBox(height: 8),
        TextButton(
          key: const Key('customer_home_search_bar'),
          onPressed: () => context.push('/categories'),
          style: TextButton.styleFrom(
            foregroundColor: AppTheme.primary,
            minimumSize: const Size(double.infinity, 48),
            alignment: Alignment.centerLeft,
            backgroundColor: AppTheme.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTheme.radiusControl),
            ),
          ).copyWith(
            side: WidgetStateBorderSide.resolveWith(
              (states) => states.contains(WidgetState.focused)
                  ? const BorderSide(color: AppTheme.primary, width: 2)
                  : const BorderSide(color: AppTheme.browseControlBorder),
            ),
          ),
          child: Row(
            children: [
              const Icon(Icons.search_rounded),
              const SizedBox(width: 10),
              Expanded(child: Text(l10n.discoveryBrowseServices)),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
        const SizedBox(height: 12),
        categoriesAsync.when(
          data: (categories) {
            return CategoryTileGrid(
              categories: categories,
              onSelected: (cat) {
                ref.read(selectedCategoryProvider.notifier).state = cat;
                context.push('/categories/${cat.id}/providers', extra: cat);
              },
            );
          },
          loading: () => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: CircularProgressIndicator(
                semanticsLabel: l10n.discoveryLoadingCategories,
              ),
            ),
          ),
          error: (_, __) => SpNotice(
            icon: Icons.error_outline_rounded,
            message: l10n.discoveryCategoriesError,
            tone: SpTone.danger,
          ),
        ),
        const HomeServiceRow(),
      ],
    );
  }
}

/// Bookings tab: the homeowner's repair bookings (US-13 / US-14 / US-15).
class _BookingsTab extends ConsumerWidget {
  const _BookingsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final bookingsAsync = ref.watch(customerBookingsProvider);

    return SpTabPage(
      gutter: AppTheme.gutter,
      children: [
        SpTabHeading(l10n.discoveryHomeBookings, color: AppTheme.browseInk),
        const SizedBox(height: 16),
        bookingsAsync.when(
          data: (bookings) {
            if (bookings.isEmpty) {
              return SpNotice(
                icon: Icons.event_note_rounded,
                message: l10n.discoveryNoBookings,
                tone: SpTone.neutral,
              );
            }
            return Column(
              children: bookings.map((booking) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _CustomerBookingCard(
                    key: Key('home_booking_${booking.id}'),
                    booking: booking,
                    onTap: () => context.push(
                      '/bookings/${booking.id}',
                      extra: booking,
                    ),
                  ),
                );
              }).toList(),
            );
          },
          loading: () => Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: CircularProgressIndicator(
                semanticsLabel: l10n.discoveryLoadingBookings,
              ),
            ),
          ),
          error: (_, __) => SpNotice(
            icon: Icons.error_outline_rounded,
            message: l10n.discoveryBookingsError,
            tone: SpTone.danger,
          ),
        ),
        const SizedBox(height: 12),
        SpSecondaryButton(
          key: const Key('home_view_booking_history_button'),
          label: l10n.homeBookingHistory,
          icon: Icons.history_rounded,
          outlineColor: AppTheme.browseControlBorder,
          wrapLabel: true,
          onPressed: () => context.push('/bookings/history'),
        ),
      ],
    );
  }
}

/// Quotes tab: the homeowner's quote requests (QUOTE-1 / SCRUM-83).
class _QuotesTab extends ConsumerStatefulWidget {
  const _QuotesTab();

  @override
  ConsumerState<_QuotesTab> createState() => _QuotesTabState();
}

class _QuotesTabState extends ConsumerState<_QuotesTab> {
  int _quoteLimit = quotePageSize;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final quotes = customerQuoteRequestsProvider(_quoteLimit);
    final quotesAsync = ref.watch(quotes);

    return SpTabPage(
      gutter: AppTheme.gutter,
      children: [
        SpTabHeading(l10n.discoveryHomeQuotes, color: AppTheme.browseInk),
        const SizedBox(height: 16),
        quotesAsync.when(
          data: (page) {
            if (page.quotes.isEmpty) {
              return SpNotice(
                icon: Icons.request_quote_outlined,
                message: l10n.discoveryNoQuotes,
                tone: SpTone.neutral,
              );
            }
            return Column(
              children: [
                for (final quote in page.quotes)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _CustomerQuoteCard(
                      key: Key('home_quote_${quote.id}'),
                      quote: quote,
                      onTap: () => context.push(
                        '/quotes/${Uri.encodeComponent(quote.id)}',
                        extra: quote,
                      ),
                    ),
                  ),
                if (page.hasMore)
                  SpSecondaryButton(
                    label: l10n.quoteLoadMore,
                    wrapLabel: true,
                    onPressed: () =>
                        setState(() => _quoteLimit += quotePageSize),
                  ),
              ],
            );
          },
          loading: () => Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: CircularProgressIndicator(
                semanticsLabel: l10n.discoveryLoadingQuotes,
              ),
            ),
          ),
          error: (_, __) => Column(
            children: [
              SpNotice(
                icon: Icons.error_outline_rounded,
                message: l10n.discoveryQuotesError,
                tone: SpTone.danger,
              ),
              const SizedBox(height: 12),
              SpSecondaryButton(
                label: l10n.bookingInboxRetry,
                wrapLabel: true,
                onPressed: () => ref.invalidate(quotes),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CustomerQuoteCard extends StatelessWidget {
  const _CustomerQuoteCard({
    super.key,
    required this.quote,
    required this.onTap,
  });

  final QuoteRequestModel quote;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusCard),
        side: const BorderSide(color: AppTheme.browseBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      quote.offeringTitle,
                      style: AppTheme.text(
                        size: 15.5,
                        weight: FontWeight.w600,
                        color: AppTheme.browseInk,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  QuoteStatusBadge(status: quote.status),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                quote.providerName,
                style: AppTheme.text(
                  size: 13.5,
                  color: AppTheme.browseSecondary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                quote.description,
                style: AppTheme.text(
                  size: 12.5,
                  color: AppTheme.browseSecondary,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CustomerBookingCard extends StatelessWidget {
  final BookingModel booking;
  final VoidCallback onTap;

  const _CustomerBookingCard({
    super.key,
    required this.booking,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusCard),
        side: const BorderSide(color: AppTheme.browseBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      booking.serviceTitle,
                      style: AppTheme.text(
                        size: 15.5,
                        weight: FontWeight.w600,
                        color: AppTheme.browseInk,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  StatusBadge(status: booking.status),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                booking.providerName,
                style: AppTheme.text(
                  size: 13.5,
                  color: AppTheme.browseSecondary,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    size: 14,
                    color: AppTheme.browseSecondary,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      booking.address,
                      style: AppTheme.text(
                        size: 12.5,
                        color: AppTheme.browseSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
