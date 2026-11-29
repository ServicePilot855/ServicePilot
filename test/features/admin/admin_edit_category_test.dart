import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:service_pilot/core/auth/auth_provider.dart';
import 'package:service_pilot/core/auth/auth_state.dart';
import 'package:service_pilot/core/constants/app_roles.dart';
import 'package:service_pilot/core/router/app_router.dart';
import 'package:service_pilot/core/theme/app_theme.dart';
import 'package:service_pilot/features/admin/screens/admin_category_list_screen.dart';
import 'package:service_pilot/features/admin/screens/admin_edit_category_screen.dart';
import 'package:service_pilot/features/auth/models/user_model.dart';
import 'package:service_pilot/features/providers/models/provider_model.dart';
import 'package:service_pilot/features/providers/providers/provider_provider.dart';
import 'package:service_pilot/features/providers/screens/provider_list_screen.dart';
import 'package:service_pilot/features/providers/services/provider_service.dart';
import 'package:service_pilot/features/services/providers/category_provider.dart';
import 'package:service_pilot/features/services/screens/categories_screen.dart';
import 'package:service_pilot/features/services/services/category_service.dart';
import 'package:service_pilot/features/services/services/firestore_category_service.dart';
import 'package:service_pilot/l10n/app_localizations.dart';
import 'package:service_pilot/shared/home/customer_home.dart';
import 'package:service_pilot/shared/widgets/sp_button.dart';

const _activeAdmin = UserModel(
  id: 'admin-1',
  fullName: 'Rith Admin',
  email: 'admin@servicepilot.app',
  phoneNumber: '012345678',
  role: AppRole.admin,
  status: 'active',
);

const _homeowner = UserModel(
  id: 'cust-1',
  fullName: 'Sokha Homeowner',
  email: 'homeowner@example.test',
  phoneNumber: '012111222',
  role: AppRole.homeowner,
  status: 'active',
);

/// An approved provider linked to the plumbing category by its ID.
const _linkedProvider = ProviderModel(
  id: 'prov-dara',
  name: 'Dara Plumbing Co.',
  categoryIds: ['cat-plumbing'],
  coverageAreas: ['Toul Kork'],
);

const _plumbingId = 'cat-plumbing';
const _oldName = 'Plumbing & Drainage';
const _newName = 'Plumbing, Pumps & Drains';
const _newDescription =
    'Leak repairs, water pump installs, bathroom fixtures and blocked drains.';

class _SwitchableAuth extends AuthNotifier {
  _SwitchableAuth(this.initialUser);

  final UserModel initialUser;

  @override
  AuthState build() => AuthStateAuthenticated(initialUser);

  @override
  Future<void> checkAuthStatus() async {}

  void switchUser(UserModel user) {
    state = AuthStateAuthenticated(user);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Widget buildApp({
    required _SwitchableAuth Function() authFactory,
    required ICategoryService categoryService,
    Locale locale = const Locale('en'),
    List<ProviderModel> providers = const [_linkedProvider],
  }) {
    return ProviderScope(
      key: UniqueKey(),
      overrides: [
        authProvider.overrideWith(authFactory),
        providerServiceProvider.overrideWithValue(
          ProviderService(initialProviders: providers),
        ),
        categoryServiceProvider.overrideWithValue(categoryService),
      ],
      child: Consumer(
        builder: (_, ref, __) => MaterialApp.router(
          routerConfig: ref.watch(appRouterProvider),
          locale: locale,
          theme: AppTheme.lightTheme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: const TextScaler.linear(1.3),
            ),
            child: child!,
          ),
        ),
      ),
    );
  }

  Future<FirestoreCategoryService> seededService(
    FakeFirebaseFirestore firestore,
  ) async {
    final service = FirestoreCategoryService(firestore: firestore);
    await service.seedInitialCategories();
    return service;
  }

  Future<void> settleSplash(WidgetTester tester) async {
    await tester.pump(const Duration(milliseconds: 2500));
    await tester.pumpAndSettle();
  }

  GoRouter routerOf(WidgetTester tester) =>
      GoRouter.of(tester.element(find.byType(Scaffold).first));

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> openPlumbingEdit(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('nav_tools')));
    await tester.pumpAndSettle();
    await tapVisible(
      tester,
      find.byKey(const Key('admin_home_edit_categories_button')),
    );
    expect(find.byType(AdminCategoryListScreen), findsOneWidget);
    await tapVisible(
      tester,
      find.byKey(const Key('admin_edit_category_row_$_plumbingId')),
    );
    expect(find.byType(AdminEditCategoryScreen), findsOneWidget);
  }

  VoidCallback? saveCallback(WidgetTester tester) => tester
      .widget<SpPrimaryButton>(
        find.byKey(const Key('admin_edit_category_submit_button')),
      )
      .onPressed;

  group('SCRUM-97 / ADM-5: edit a service category', () {
    testWidgets(
        'admin edit appears in customer discovery and provider links survive',
        (tester) async {
      final firestore = FakeFirebaseFirestore();
      final service = await seededService(firestore);
      final auth = _SwitchableAuth(_activeAdmin);

      await tester.pumpWidget(
        buildApp(authFactory: () => auth, categoryService: service),
      );
      await settleSplash(tester);
      await openPlumbingEdit(tester);

      // Prefilled with the stored values; nothing to save yet.
      expect(find.text(_oldName), findsOneWidget);
      expect(saveCallback(tester), isNull);
      expect(
        find.byKey(const Key('admin_edit_category_links_notice')),
        findsOneWidget,
      );

      await tester.enterText(
        find.byKey(const Key('admin_edit_category_name_field')),
        _newName,
      );
      await tester.enterText(
        find.byKey(const Key('admin_edit_category_description_field')),
        _newDescription,
      );
      await tester.pump();
      expect(saveCallback(tester), isNotNull);

      await tapVisible(
        tester,
        find.byKey(const Key('admin_edit_category_submit_button')),
      );
      expect(find.text('Category updated'), findsOneWidget);
      expect(
        find.text('Homeowners now see $_newName with the updated details.'),
        findsOneWidget,
      );

      final stored =
          (await firestore.collection('categories').doc(_plumbingId).get())
              .data()!;
      expect(stored['id'], _plumbingId);
      expect(stored['name'], _newName);
      expect(stored['description'], _newDescription);
      expect(stored['iconName'], 'plumbing');

      await tester.tap(find.byKey(const Key('admin_edit_category_done_button')));
      await tester.pumpAndSettle();
      expect(find.byType(AdminCategoryListScreen), findsOneWidget);
      expect(find.text(_newName), findsOneWidget);
      expect(find.text(_oldName), findsNothing);

      // The homeowner sees the corrected text under the same category ID.
      auth.switchUser(_homeowner);
      routerOf(tester).go('/home/customer');
      await tester.pumpAndSettle();
      expect(find.byType(CustomerHome), findsOneWidget);
      final homeCard = find.byKey(const Key('home_category_$_plumbingId'));
      await tester.scrollUntilVisible(
        homeCard,
        150,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        find.descendant(of: homeCard, matching: find.text(_newName)),
        findsOneWidget,
      );
      expect(find.text(_oldName), findsNothing);

      routerOf(tester).go('/categories');
      await tester.pumpAndSettle();
      expect(find.byType(CategoriesScreen), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('category_search_field')),
        'pumps',
      );
      await tester.pumpAndSettle();
      final card = find.byKey(const Key('category_card_$_plumbingId'));
      expect(card, findsOneWidget);
      expect(
        find.descendant(of: card, matching: find.text(_newName)),
        findsOneWidget,
      );

      // The provider linked to cat-plumbing still lists under it.
      await tester.tap(card);
      await tester.pumpAndSettle();
      expect(find.byType(ProviderListScreen), findsOneWidget);
      expect(find.text('Dara Plumbing Co.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('invalid and duplicate edits leave the record unchanged',
        (tester) async {
      final firestore = FakeFirebaseFirestore();
      final service = await seededService(firestore);
      final before =
          (await firestore.collection('categories').doc(_plumbingId).get())
              .data();

      await tester.pumpWidget(
        buildApp(
          authFactory: () => _SwitchableAuth(_activeAdmin),
          categoryService: service,
        ),
      );
      await settleSplash(tester);
      await openPlumbingEdit(tester);

      final nameField = find.byKey(const Key('admin_edit_category_name_field'));
      final descriptionField =
          find.byKey(const Key('admin_edit_category_description_field'));
      final save = find.byKey(const Key('admin_edit_category_submit_button'));

      // Blank fields fail validation.
      await tester.enterText(nameField, '   ');
      await tester.enterText(descriptionField, '');
      await tester.pump();
      await tapVisible(tester, save);
      expect(find.text('Enter a category name.'), findsOneWidget);
      expect(find.text('Enter a category description.'), findsOneWidget);
      expect(find.text('Category updated'), findsNothing);

      // Another category's name, in different case, is a duplicate.
      await tester.enterText(nameField, 'electrical & wiring');
      await tester.enterText(descriptionField, _newDescription);
      await tester.pump();
      await tapVisible(tester, save);
      expect(
        find.byKey(const Key('admin_edit_category_error_notice')),
        findsOneWidget,
      );
      expect(
        find.text('A category with that name already exists.'),
        findsOneWidget,
      );

      // Typing again clears the notice.
      await tester.enterText(nameField, 'Electrical');
      await tester.pump();
      expect(
        find.byKey(const Key('admin_edit_category_error_notice')),
        findsNothing,
      );

      final after =
          (await firestore.collection('categories').doc(_plumbingId).get())
              .data();
      expect(after, before);
    });

    testWidgets('non-admins and suspended admins cannot reach the edit tools',
        (tester) async {
      final firestore = FakeFirebaseFirestore();
      final service = await seededService(firestore);
      final before =
          (await firestore.collection('categories').doc(_plumbingId).get())
              .data();
      final targets = [
        AdminCategoryListScreen.path,
        AdminEditCategoryScreen.pathFor(_plumbingId),
      ];

      final users = [
        for (final role in [
          AppRole.homeowner,
          AppRole.independentProvider,
          AppRole.company,
          AppRole.companyTechnician,
        ])
          _homeowner.copyWith(id: 'user-${role.name}', role: role),
        _activeAdmin.copyWith(status: 'suspended'),
      ];

      for (final user in users) {
        await tester.pumpWidget(
          buildApp(
            authFactory: () => _SwitchableAuth(user),
            categoryService: service,
          ),
        );
        await settleSplash(tester);

        for (final target in targets) {
          final router = routerOf(tester);
          router.go(target);
          await tester.pumpAndSettle();
          expect(
            router.routerDelegate.currentConfiguration.uri.path,
            user.role.homeRoute,
            reason: '${user.role} ${user.status} -> $target',
          );
          expect(find.byType(AdminCategoryListScreen), findsNothing);
          expect(find.byType(AdminEditCategoryScreen), findsNothing);
        }
      }

      // Defence in depth: the screens themselves refuse a non-admin.
      for (final screen in const <Widget>[
        AdminCategoryListScreen(),
        AdminEditCategoryScreen(categoryId: _plumbingId),
      ]) {
        await tester.pumpWidget(
          ProviderScope(
            key: UniqueKey(),
            overrides: [
              authProvider.overrideWith(() => _SwitchableAuth(_homeowner)),
              categoryServiceProvider.overrideWithValue(service),
            ],
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: screen,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Admin access required'), findsOneWidget);
        expect(
          find.byKey(const Key('admin_edit_category_submit_button')),
          findsNothing,
        );
        expect(
          find.byKey(const Key('admin_edit_category_row_$_plumbingId')),
          findsNothing,
        );
      }

      final after =
          (await firestore.collection('categories').doc(_plumbingId).get())
              .data();
      expect(after, before);
    });

    testWidgets('an unknown category shows a not-found state with no form',
        (tester) async {
      final firestore = FakeFirebaseFirestore();
      final service = await seededService(firestore);

      await tester.pumpWidget(
        buildApp(
          authFactory: () => _SwitchableAuth(_activeAdmin),
          categoryService: service,
        ),
      );
      await settleSplash(tester);
      routerOf(tester).go(AdminEditCategoryScreen.pathFor('cat-missing'));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('admin_edit_category_not_found')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('admin_edit_category_submit_button')),
        findsNothing,
      );
    });

    testWidgets('list and form fit 320dp at 1.3x in English and Khmer',
        (tester) async {
      tester.view.physicalSize = const Size(320, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      for (final locale in const [Locale('en'), Locale('km')]) {
        final service = await seededService(FakeFirebaseFirestore());
        await tester.pumpWidget(
          buildApp(
            authFactory: () => _SwitchableAuth(_activeAdmin),
            categoryService: service,
            locale: locale,
            // The dashboard's provider queue card overflows at 320dp on its
            // own (admin_home.dart status chip); keep this check on ADM-5.
            providers: const [],
          ),
        );
        await settleSplash(tester);
        await openPlumbingEdit(tester);
        expect(tester.takeException(), isNull, reason: '$locale');
      }
    });
  });
}
