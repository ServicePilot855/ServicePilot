import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:service_pilot/core/auth/auth_provider.dart';
import 'package:service_pilot/core/auth/auth_state.dart';
import 'package:service_pilot/core/constants/app_roles.dart';
import 'package:service_pilot/core/router/app_router.dart';
import 'package:service_pilot/core/theme/app_theme.dart';
import 'package:service_pilot/features/auth/models/user_model.dart';
import 'package:service_pilot/features/auth/screens/login_screen.dart';
import 'package:service_pilot/features/providers/screens/provider_detail_screen.dart';
import 'package:service_pilot/features/services/widgets/category_tile.dart';
import 'package:service_pilot/features/services/widgets/home_service_row.dart';
import 'package:service_pilot/l10n/l10n.dart';

class _SignedIn extends AuthNotifier {
  _SignedIn(this.user);

  final UserModel user;

  @override
  AuthState build() => AuthStateAuthenticated(user);

  @override
  Future<void> logout() async => state = const AuthStateUnauthenticated();
}

UserModel _user(AppRole role, {String status = 'active'}) => UserModel(
      id: 'user-1',
      fullName: 'Sokha Chan',
      email: 'sokha@example.test',
      phoneNumber: '012345678',
      role: role,
      status: status,
      companyId: role == AppRole.companyTechnician ? 'company-1' : null,
      companyName: role == AppRole.companyTechnician ? 'Fix Co.' : null,
    );

/// Bottom navigation of the role homes.
void main() {
  Future<void> open(
    WidgetTester tester,
    UserModel user, {
    Locale locale = const Locale('en'),
    double width = 360,
    double textScale = 1,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, 720);
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final dispatcher = tester.binding.platformDispatcher;
    dispatcher.defaultRouteNameTestValue = user.role.homeRoute;
    addTearDown(dispatcher.clearDefaultRouteNameTestValue);

    await tester.pumpWidget(ProviderScope(
      overrides: [authProvider.overrideWith(() => _SignedIn(user))],
      child: Consumer(
        builder: (_, ref, __) => MaterialApp.router(
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          theme: AppTheme.lightTheme,
          routerConfig: ref.watch(appRouterProvider),
        ),
      ),
    ));
    await tester.pumpAndSettle();
  }

  Future<void> openTab(WidgetTester tester, String id) async {
    await tester.tap(find.byKey(Key('nav_$id')));
    await tester.pumpAndSettle();
  }

  const tabsByRole = {
    AppRole.homeowner: ['home', 'bookings', 'quotes', 'account'],
    AppRole.independentProvider: ['jobs', 'quotes', 'services', 'account'],
    AppRole.company: ['jobs', 'quotes', 'services', 'account'],
    AppRole.companyTechnician: ['jobs', 'account'],
    AppRole.admin: ['overview', 'tools', 'account'],
  };

  for (final entry in tabsByRole.entries) {
    for (final language in ['en', 'km']) {
      testWidgets(
          '${entry.key.value} tabs fit in $language at 320dp and 130% text',
          (tester) async {
        await open(
          tester,
          _user(entry.key),
          locale: Locale(language),
          width: 320,
          textScale: 1.3,
        );

        for (final id in entry.value) {
          expect(find.byKey(Key('nav_$id')), findsOneWidget);
        }
        expect(find.byType(NavigationDestination),
            findsNWidgets(entry.value.length));
        for (final id in entry.value) {
          await openTab(tester, id);
          expect(tester.takeException(), isNull, reason: 'tab $id');
        }
      });
    }
  }

  testWidgets('homeowner tabs each show their own page', (tester) async {
    await open(tester, _user(AppRole.homeowner));

    expect(find.byKey(const Key('customer_home_search_bar')), findsOneWidget);
    expect(find.text('My repair bookings'), findsNothing);

    await openTab(tester, 'bookings');
    expect(find.text('My repair bookings'), findsOneWidget);
    expect(
      find.byKey(const Key('home_view_booking_history_button')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('customer_home_search_bar')).hitTestable(),
      findsNothing,
    );

    await openTab(tester, 'quotes');
    expect(find.text('My quote requests'), findsOneWidget);

    await openTab(tester, 'account');
    expect(find.text('Sokha Chan'), findsOneWidget);
    expect(find.text('sokha@example.test'), findsOneWidget);
    expect(find.text('012345678'), findsOneWidget);
  });

  testWidgets('system Back returns to the first tab', (tester) async {
    await open(tester, _user(AppRole.homeowner));
    await openTab(tester, 'account');
    expect(find.byKey(const Key('account_log_out_button')), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('customer_home_search_bar')).hitTestable(),
      findsOneWidget,
    );
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      0,
    );
  });

  testWidgets('a suspended provider starts on Services without Jobs or Quotes',
      (tester) async {
    await open(
      tester,
      _user(AppRole.independentProvider, status: 'suspended'),
    );

    expect(find.byKey(const Key('nav_jobs')), findsNothing);
    expect(find.byKey(const Key('nav_quotes')), findsNothing);
    expect(find.byKey(const Key('add_offering_button')), findsOneWidget);
    expect(find.text('Hello, Sokha'), findsOneWidget);
  });

  testWidgets('Log out on the Account tab returns to the login screen',
      (tester) async {
    await open(tester, _user(AppRole.companyTechnician));
    await openTab(tester, 'account');
    expect(find.text('Fix Co.'), findsOneWidget);

    await tester.tap(find.byKey(const Key('account_log_out_button')));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('home categories are a bento grid of tinted tiles',
      (tester) async {
    await open(tester, _user(AppRole.homeowner));

    final tiles = tester.widgetList<CategoryTile>(find.byType(CategoryTile));
    expect(tiles.length, greaterThan(2));
    expect(tiles.first.featured, isTrue);
    expect(tiles.elementAt(1).featured, isFalse);
    expect(tiles.first.tone, isNot(tiles.elementAt(1).tone));

    final finder = find.byType(CategoryTile);
    final wide = tester.getSize(finder.at(0));
    final left = tester.getRect(finder.at(1));
    final right = tester.getRect(finder.at(2));
    expect(left.width, lessThan(wide.width / 2));
    expect(left.top, right.top);
    expect(left.height, right.height);
    expect(left.right, lessThan(right.left));
    expect(left.height, greaterThanOrEqualTo(48));
  });

  testWidgets('available services scroll sideways and open their provider',
      (tester) async {
    await open(tester, _user(AppRole.homeowner));

    final row = find.byKey(const Key('home_service_row'));
    await tester.scrollUntilVisible(
      row,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    final cards = find.byType(HomeServiceCard);
    expect(cards, findsAtLeastNWidgets(2));
    expect(
      tester.getTopLeft(cards.at(1)).dx,
      greaterThan(tester.getTopRight(cards.at(0)).dx),
    );

    final before = tester.getTopLeft(cards.at(0)).dx;
    await tester.drag(row, const Offset(-150, 0));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(cards.at(0)).dx, lessThan(before));

    await tester.drag(row, const Offset(150, 0));
    await tester.pumpAndSettle();
    await tester.tap(cards.at(0));
    await tester.pumpAndSettle();
    expect(find.byType(ProviderDetailScreen), findsOneWidget);
  });

  testWidgets('available services scroll sideways with a mouse drag',
      (tester) async {
    await open(tester, _user(AppRole.homeowner));

    final row = find.byKey(const Key('home_service_row'));
    await tester.scrollUntilVisible(
      row,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    final cards = find.byType(HomeServiceCard);
    final before = tester.getTopLeft(cards.at(0)).dx;

    await tester.drag(
      row,
      const Offset(-150, 0),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();

    expect(tester.getTopLeft(cards.at(0)).dx, lessThan(before));
  });
}
