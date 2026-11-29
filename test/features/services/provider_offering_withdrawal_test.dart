import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:service_pilot/core/auth/auth_provider.dart';
import 'package:service_pilot/core/auth/auth_state.dart';
import 'package:service_pilot/core/constants/app_roles.dart';
import 'package:service_pilot/core/theme/app_theme.dart';
import 'package:service_pilot/features/auth/models/user_model.dart';
import 'package:service_pilot/features/providers/models/provider_model.dart';
import 'package:service_pilot/features/services/models/offering_model.dart';
import 'package:service_pilot/features/services/providers/offering_provider.dart';
import 'package:service_pilot/features/services/services/offering_service.dart';
import 'package:service_pilot/features/services/widgets/provider_offering_list.dart';
import 'package:service_pilot/l10n/app_localizations.dart';

class _MockAuthNotifier extends AuthNotifier {
  final UserModel _user;
  _MockAuthNotifier(this._user);

  @override
  AuthState build() => AuthStateAuthenticated(_user);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const providerUser = UserModel(
    id: 'prov-virak-ac',
    fullName: 'Virak Chan',
    email: 'technician@test.com',
    phoneNumber: '+85512345678',
    role: AppRole.independentProvider,
    status: 'active',
  );

  OfferingModel offering({bool isActive = true}) => OfferingModel(
        id: 'offering-1',
        providerId: 'prov-virak-ac',
        providerName: 'Virak Chan',
        providerType: ProviderType.independent,
        categoryId: 'cat-ac',
        categoryName: 'Air Conditioner Repair & Care',
        title: 'Split Unit Deep Coil Wash',
        description: 'High-pressure coil wash and drain unclogging.',
        pricingMode: OfferingPricingMode.fixed,
        price: 25.0,
        isActive: isActive,
      );

  Widget app(OfferingService service) {
    return ProviderScope(
      overrides: [
        offeringServiceProvider.overrideWithValue(service),
        authProvider.overrideWith(() => _MockAuthNotifier(providerUser)),
      ],
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(
          body: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: ProviderOfferingList(
                providerId: 'prov-virak-ac',
                providerName: 'Virak Chan',
              ),
            ),
          ),
        ),
      ),
    );
  }

  group('SCRUM-79 / OFFER-4: owner withdraws a listing from the dashboard', () {
    testWidgets('withdraw flow marks the listing withdrawn and offers republish',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final service = OfferingService(initialOfferings: [offering()]);
      await tester.pumpWidget(app(service));
      await tester.pumpAndSettle();

      final withdraw = find.byKey(const ValueKey('withdraw_offering_offering-1'));
      expect(withdraw, findsOneWidget);

      await tester.tap(withdraw);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('withdraw_offering_dialog')), findsOneWidget);

      await tester.tap(find.byKey(const Key('withdraw_offering_confirm_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('badge_withdrawn_offering-1')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('republish_offering_offering-1')),
        findsOneWidget,
      );
      expect((await service.getOfferingById('offering-1'))?.isActive, isFalse);
    });

    testWidgets('keeping the listing live leaves it unchanged', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final service = OfferingService(initialOfferings: [offering()]);
      await tester.pumpWidget(app(service));
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const ValueKey('withdraw_offering_offering-1')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const Key('offering_availability_keep_button')),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('withdraw_offering_dialog')), findsNothing);
      expect((await service.getOfferingById('offering-1'))?.isActive, isTrue);
    });

    testWidgets('a withdrawn listing can be republished from the dashboard',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final service = OfferingService(
        initialOfferings: [offering(isActive: false)],
      );
      await tester.pumpWidget(app(service));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('badge_withdrawn_offering-1')), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey('republish_offering_offering-1')),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('republish_offering_dialog')), findsOneWidget);

      await tester.tap(
        find.byKey(const Key('republish_offering_confirm_button')),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('badge_withdrawn_offering-1')), findsNothing);
      expect((await service.getOfferingById('offering-1'))?.isActive, isTrue);
    });
  });
}
