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
import 'package:service_pilot/features/admin/screens/admin_add_category_screen.dart';
import 'package:service_pilot/features/auth/models/user_model.dart';
import 'package:service_pilot/features/providers/providers/provider_provider.dart';
import 'package:service_pilot/features/providers/services/provider_service.dart';
import 'package:service_pilot/features/services/providers/category_provider.dart';
import 'package:service_pilot/features/services/screens/categories_screen.dart';
import 'package:service_pilot/features/services/services/category_service.dart';
import 'package:service_pilot/features/services/services/firestore_category_service.dart';
import 'package:service_pilot/l10n/app_localizations.dart';
import 'package:service_pilot/shared/home/customer_home.dart';

const _activeAdmin = UserModel(
  id: 'admin-1',
  fullName: 'Saoly Admin',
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
    ICategoryService? categoryService,
    Locale locale = const Locale('en'),
  }) {
    return ProviderScope(
      key: UniqueKey(),
      overrides: [
        authProvider.overrideWith(authFactory),
        providerServiceProvider.overrideWithValue(
          ProviderService(initialProviders: const []),
        ),
        if (categoryService != null)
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

  group('SCRUM-96 / ADM-4: Add Service Category UI, Visibility & Access', () {
    testWidgets(
        'authorized admin creates category and homeowner sees it in discovery',
        (tester) async {
      final firestore = FakeFirebaseFirestore();
      final categoryService = FirestoreCategoryService(firestore: firestore);
      await categoryService.seedInitialCategories();
      final authNotifier = _SwitchableAuth(_activeAdmin);

      await tester.pumpWidget(
        buildApp(
          authFactory: () => authNotifier,
          categoryService: categoryService,
        ),
      );
      await tester.pump(const Duration(milliseconds: 2500));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('nav_tools')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('admin_home_add_category_button')));
      await tester.pumpAndSettle();
      expect(find.byType(AdminAddCategoryScreen), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('admin_category_name_field')),
        'Pest Control',
      );
      await tester.enterText(
        find.byKey(const Key('admin_category_description_field')),
        'Termite treatment, rodent control, and home spraying.',
      );
      final iconChip = find.byKey(const Key('admin_category_icon_cleaning'));
      await tester.ensureVisible(iconChip);
      await tester.tap(iconChip);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('admin_add_category_submit_button')));
      await tester.pumpAndSettle();

      expect(find.text('Category saved'), findsOneWidget);
      expect(
        find.text(
          'Pest Control is now active and visible in homeowner service discovery.',
        ),
        findsOneWidget,
      );

      final stored =
          await firestore.collection('categories').doc('cat-pest-control').get();
      expect(stored.exists, isTrue);
      expect(stored.data()?['name'], equals('Pest Control'));

      await tester.tap(find.byKey(const Key('admin_add_category_done_button')));
      await tester.pumpAndSettle();

      authNotifier.switchUser(_homeowner);
      final router = GoRouter.of(tester.element(find.byType(Scaffold).first));
      router.go('/home/customer');
      await tester.pumpAndSettle();

      expect(find.byType(CustomerHome), findsOneWidget);
      final homeCard = find.byKey(const Key('home_category_cat-pest-control'));
      await tester.scrollUntilVisible(
        homeCard,
        150,
        scrollable: find.byType(Scrollable).first,
      );
      expect(homeCard, findsOneWidget);
      expect(find.text('Pest Control'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.byKey(const Key('customer_home_search_bar')),
        -150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byKey(const Key('customer_home_search_bar')));
      await tester.pumpAndSettle();

      expect(find.byType(CategoriesScreen), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('category_search_field')),
        'termite',
      );
      await tester.pumpAndSettle();
      expect(find.text('Pest Control'), findsOneWidget);

      await tester.tap(find.byKey(const Key('category_card_cat-pest-control')));
      await tester.pumpAndSettle();
      expect(find.text('Pest Control'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('invalid and duplicate submissions save no category',
        (tester) async {
      final firestore = FakeFirebaseFirestore();
      final categoryService = FirestoreCategoryService(firestore: firestore);
      await categoryService.seedInitialCategories();
      final authNotifier = _SwitchableAuth(_activeAdmin);

      await tester.pumpWidget(
        buildApp(
          authFactory: () => authNotifier,
          categoryService: categoryService,
        ),
      );
      await tester.pump(const Duration(milliseconds: 2500));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('nav_tools')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('admin_home_add_category_button')));
      await tester.pumpAndSettle();

      // Missing required name & description
      await tester.tap(find.byKey(const Key('admin_add_category_submit_button')));
      await tester.pumpAndSettle();
      expect(find.text('Enter a category name.'), findsOneWidget);
      expect(find.text('Enter a category description.'), findsOneWidget);

      // Whitespace-only input
      await tester.enterText(
        find.byKey(const Key('admin_category_name_field')),
        '   ',
      );
      await tester.enterText(
        find.byKey(const Key('admin_category_description_field')),
        '   ',
      );
      await tester.tap(find.byKey(const Key('admin_add_category_submit_button')));
      await tester.pumpAndSettle();
      expect(find.text('Enter a category name.'), findsOneWidget);
      expect(find.text('Enter a category description.'), findsOneWidget);

      // Duplicate existing category name
      await tester.enterText(
        find.byKey(const Key('admin_category_name_field')),
        'Plumbing & Drainage',
      );
      await tester.enterText(
        find.byKey(const Key('admin_category_description_field')),
        'Duplicate plumbing description',
      );
      await tester.tap(find.byKey(const Key('admin_add_category_submit_button')));
      await tester.pumpAndSettle();
      expect(
        find.text('A category with that name already exists.'),
        findsOneWidget,
      );

      final docs = await firestore.collection('categories').get();
      expect(docs.docs, hasLength(CategoryService.defaultCategories.length));
    });

    testWidgets(
        'non-admin and suspended admin cannot open /admin/categories/new',
        (tester) async {
      final firestore = FakeFirebaseFirestore();
      final categoryService = FirestoreCategoryService(firestore: firestore);

      for (final role in [
        AppRole.homeowner,
        AppRole.independentProvider,
        AppRole.company,
        AppRole.companyTechnician,
      ]) {
        await tester.pumpWidget(
          buildApp(
            authFactory: () => _SwitchableAuth(
              _homeowner.copyWith(id: 'user-${role.name}', role: role),
            ),
            categoryService: categoryService,
          ),
        );
        await tester.pump(const Duration(milliseconds: 2500));
        await tester.pumpAndSettle();

        final router = GoRouter.of(tester.element(find.byType(Scaffold).first));
        router.go(AdminAddCategoryScreen.path);
        await tester.pumpAndSettle();

        expect(
          router.routerDelegate.currentConfiguration.uri.path,
          equals(role.homeRoute),
        );
        expect(find.byType(AdminAddCategoryScreen), findsNothing);
      }

      // Suspended admin is also blocked by router redirect
      await tester.pumpWidget(
        buildApp(
          authFactory: () => _SwitchableAuth(
            _activeAdmin.copyWith(status: 'suspended'),
          ),
          categoryService: categoryService,
        ),
      );
      await tester.pump(const Duration(milliseconds: 2500));
      await tester.pumpAndSettle();

      final adminRouter =
          GoRouter.of(tester.element(find.byType(Scaffold).first));
      adminRouter.go(AdminAddCategoryScreen.path);
      await tester.pumpAndSettle();
      expect(find.byType(AdminAddCategoryScreen), findsNothing);

      // Direct widget defense-in-depth renders access denied without form
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authProvider.overrideWith(
              () => _SwitchableAuth(
                _homeowner,
              ),
            ),
            categoryServiceProvider.overrideWithValue(categoryService),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const AdminAddCategoryScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('admin_add_category_access_denied')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('admin_add_category_submit_button')),
        findsNothing,
      );
    });

    testWidgets('renders in English and Khmer at 320dp with 1.3x scale without overflow',
        (tester) async {
      for (final locale in [const Locale('en'), const Locale('km')]) {
        tester.view.physicalSize = const Size(320, 720);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          buildApp(
            authFactory: () => _SwitchableAuth(_activeAdmin),
            categoryService: FirestoreCategoryService(),
            locale: locale,
          ),
        );
        await tester.pump(const Duration(milliseconds: 2500));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('nav_tools')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('admin_home_add_category_button')));
        await tester.pumpAndSettle();

        expect(find.byType(AdminAddCategoryScreen), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    });
  });
}
