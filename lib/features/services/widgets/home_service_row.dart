import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_pilot/core/theme/app_theme.dart';
import 'package:service_pilot/features/services/models/offering_model.dart';
import 'package:service_pilot/features/services/providers/offering_provider.dart';
import 'package:service_pilot/l10n/l10n.dart';

/// "Available services" on the Home tab: live offerings in a row that scrolls
/// sideways. A card opens the provider who lists the service.
///
/// The section, heading included, is left out while loading and when there
/// is nothing to show, so the Home tab never shows an empty shelf.
class HomeServiceRow extends ConsumerWidget {
  const HomeServiceRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final offerings = ref.watch(homeOfferingsProvider).valueOrNull ?? const [];
    if (offerings.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 28),
        Semantics(
          header: true,
          child: Text(
            context.l10n.homeServicesTitle,
            style: AppTheme.display(size: 18, color: AppTheme.browseInk),
          ),
        ),
        const SizedBox(height: 12),
        _SidewaysScroller(
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < offerings.length; i++) ...[
                  if (i > 0) const SizedBox(width: 12),
                  HomeServiceCard(
                    key: Key('home_service_${offerings[i].id}'),
                    offering: offerings[i],
                    onTap: () => context.push(
                      '/providers/${Uri.encodeComponent(offerings[i].providerId)}',
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// The scrolling part of the services row.
///
/// Flutter only drags scroll views with touch by default, so on the web a
/// mouse could not move the row. This lets a mouse or trackpad drag it, and
/// shows a scrollbar under the cards when a mouse is likely, so people can
/// see there is more and drag the thumb.
class _SidewaysScroller extends StatefulWidget {
  const _SidewaysScroller({required this.child});

  final Widget child;

  @override
  State<_SidewaysScroller> createState() => _SidewaysScrollerState();
}

class _SidewaysScrollerState extends State<_SidewaysScroller> {
  final _controller = ScrollController();

  static bool get _pointerPlatform =>
      kIsWeb ||
      defaultTargetPlatform == TargetPlatform.windows ||
      defaultTargetPlatform == TargetPlatform.macOS ||
      defaultTargetPlatform == TargetPlatform.linux;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final showBar = _pointerPlatform;
    return LayoutBuilder(
      builder: (context, constraints) {
        // On a phone the row slides through the page gutter to the screen
        // edge. On a wide screen the page is capped, so cards painted past
        // the column could not be grabbed; clip the row to the column there.
        final wide =
            MediaQuery.sizeOf(context).width - constraints.maxWidth > 80;
        return ScrollConfiguration(
          behavior: ScrollConfiguration.of(context).copyWith(
            dragDevices: PointerDeviceKind.values.toSet(),
            scrollbars: false,
          ),
          child: Scrollbar(
            controller: _controller,
            thumbVisibility: showBar,
            child: SingleChildScrollView(
              key: const Key('home_service_row'),
              controller: _controller,
              scrollDirection: Axis.horizontal,
              clipBehavior: wide ? Clip.hardEdge : Clip.none,
              padding: EdgeInsets.only(bottom: showBar ? 14 : 0),
              child: widget.child,
            ),
          ),
        );
      },
    );
  }
}

/// One service in the Home row: title, who offers it, and the price or the
/// words "Quote Required".
class HomeServiceCard extends StatelessWidget {
  const HomeServiceCard({
    super.key,
    required this.offering,
    required this.onTap,
  });

  final OfferingModel offering;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final price = offering.isQuoteRequired
        ? l10n.offeringBadgeQuoteRequired
        : offering.priceDisplay;

    return Semantics(
      button: true,
      label: l10n.homeServiceOpenSemantics(
        offering.title,
        offering.providerName,
      ),
      child: SizedBox(
        width: 216,
        child: Material(
          color: AppTheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusCard),
            side: const BorderSide(color: AppTheme.browseBorder),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            focusColor: AppTheme.primarySoft,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    offering.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.text(
                      size: 15.5,
                      weight: FontWeight.w700,
                      color: AppTheme.browseInk,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    offering.providerName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.text(
                      size: 13.5,
                      color: AppTheme.browseSecondary,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Spacer(),
                  Text(
                    price,
                    style: AppTheme.text(
                      size: 15,
                      weight: FontWeight.w700,
                      color: offering.isQuoteRequired
                          ? AppTheme.browseSecondary
                          : AppTheme.primary,
                      height: 1.4,
                    ).copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
