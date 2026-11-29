import 'package:flutter/material.dart';
import 'package:service_pilot/core/theme/app_theme.dart';
import 'package:service_pilot/l10n/l10n.dart';
import 'package:service_pilot/shared/widgets/sp_layout.dart';

/// One destination in the bottom navigation bar of a role home.
class SpTab {
  const SpTab({
    required this.id,
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.builder,
  });

  /// Stable name; the bar item gets the key `nav_<id>`.
  final String id;
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final WidgetBuilder builder;
}

/// Role home: one page per tab with a bottom navigation bar.
///
/// A tab is built the first time it is opened and then kept, so its scroll
/// position and loaded lists survive switching. System Back on any other tab
/// returns to the first tab before leaving the app.
class SpTabScaffold extends StatefulWidget {
  const SpTabScaffold({
    super.key,
    required this.tabs,
    this.backgroundColor = AppTheme.background,
  }) : assert(tabs.length >= 2);

  final List<SpTab> tabs;
  final Color backgroundColor;

  @override
  State<SpTabScaffold> createState() => _SpTabScaffoldState();
}

class _SpTabScaffoldState extends State<SpTabScaffold> {
  late String _currentId = widget.tabs.first.id;
  late final Set<String> _opened = {_currentId};

  void _select(String id) {
    if (id == _currentId) return;
    setState(() {
      _currentId = id;
      _opened.add(id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final tabs = widget.tabs;
    // A tab can disappear when the account's permissions change.
    var index = tabs.indexWhere((tab) => tab.id == _currentId);
    if (index < 0) {
      index = 0;
      _currentId = tabs.first.id;
      _opened.add(_currentId);
    }

    return PopScope(
      canPop: index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _select(tabs.first.id);
      },
      child: Scaffold(
        backgroundColor: widget.backgroundColor,
        body: IndexedStack(
          index: index,
          children: [
            for (final tab in tabs)
              KeyedSubtree(
                key: ValueKey('tab_page_${tab.id}'),
                child: _opened.contains(tab.id)
                    ? Builder(builder: tab.builder)
                    : const SizedBox.shrink(),
              ),
          ],
        ),
        bottomNavigationBar: Semantics(
          container: true,
          label: context.l10n.navBarLabel,
          child: DecoratedBox(
            decoration: const BoxDecoration(
              color: AppTheme.surface,
              border: Border(top: BorderSide(color: AppTheme.border)),
            ),
            child: NavigationBar(
              selectedIndex: index,
              onDestinationSelected: (i) => _select(tabs[i].id),
              destinations: [
                for (final tab in tabs)
                  NavigationDestination(
                    key: Key('nav_${tab.id}'),
                    icon: Icon(tab.icon),
                    selectedIcon: Icon(tab.selectedIcon),
                    label: tab.label,
                    tooltip: '',
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Scrolling body of one tab: safe area, gutters and the content width cap.
class SpTabPage extends StatelessWidget {
  const SpTabPage({super.key, required this.children, this.gutter = 16});

  final List<Widget> children;
  final double gutter;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(gutter, 16, gutter, 24),
        child: SpContentWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: children,
          ),
        ),
      ),
    );
  }
}

/// The heading of a tab that is not a greeting.
class SpTabHeading extends StatelessWidget {
  const SpTabHeading(this.title,
      {super.key, this.color = AppTheme.textPrimary});

  final String title;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(title, style: AppTheme.display(size: 20, color: color)),
    );
  }
}
