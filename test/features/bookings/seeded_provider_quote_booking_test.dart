import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:service_pilot/core/auth/auth_provider.dart';
import 'package:service_pilot/core/auth/auth_state.dart';
import 'package:service_pilot/core/constants/app_roles.dart';
import 'package:service_pilot/core/constants/booking_status.dart';
import 'package:service_pilot/core/router/app_router.dart';
import 'package:service_pilot/core/theme/app_theme.dart';
import 'package:service_pilot/features/auth/models/user_model.dart';
import 'package:service_pilot/features/bookings/models/booking_model.dart';
import 'package:service_pilot/features/bookings/models/booking_request.dart';
import 'package:service_pilot/features/bookings/models/quote_booking_request.dart';
import 'package:service_pilot/features/bookings/providers/booking_provider.dart';
import 'package:service_pilot/features/bookings/screens/incoming_booking_screen.dart';
import 'package:service_pilot/features/bookings/screens/provider_booking_detail_screen.dart';
import 'package:service_pilot/features/bookings/services/booking_photo_uploader.dart';
import 'package:service_pilot/features/bookings/services/firestore_booking_service.dart';
import 'package:service_pilot/features/providers/models/provider_model.dart';
import 'package:service_pilot/features/providers/providers/provider_provider.dart';
import 'package:service_pilot/features/providers/services/provider_service.dart';
import 'package:service_pilot/features/quotes/models/quote_request_input.dart';
import 'package:service_pilot/features/quotes/providers/quote_provider.dart';
import 'package:service_pilot/features/quotes/services/firestore_quote_service.dart';
import 'package:service_pilot/features/services/models/offering_model.dart';
import 'package:service_pilot/l10n/app_localizations.dart';

const _homeowner = UserModel(
  id: 'cust-1',
  fullName: 'Sokha Homeowner',
  email: 'homeowner@example.test',
  phoneNumber: '+85512000111',
  role: AppRole.homeowner,
  status: 'active',
);

const _seededTechAccount = UserModel(
  id: 'auth-uid-virak',
  fullName: 'Virak Chan',
  email: 'technician@test.com',
  phoneNumber: '+85587654321',
  role: AppRole.independentProvider,
  status: 'active',
);

const _seededCompanyAccount = UserModel(
  id: 'auth-uid-fixco',
  fullName: 'Sophea Lim',
  email: 'company@test.com',
  phoneNumber: '+85511223344',
  role: AppRole.company,
  status: 'active',
);

const _standardProviderAccount = UserModel(
  id: 'prov-standard-1',
  fullName: 'Standard Tech',
  email: 'standard@example.test',
  phoneNumber: '+85512999888',
  role: AppRole.independentProvider,
  status: 'active',
);

const _unrelatedProviderAccount = UserModel(
  id: 'prov-unrelated-9',
  fullName: 'Unrelated Tech',
  email: 'unrelated@example.test',
  phoneNumber: '+85512777666',
  role: AppRole.independentProvider,
  status: 'active',
);

class _FakePhotoUploader implements IBookingPhotoUploader {
  @override
  Future<List<String>> upload({
    required String customerId,
    required String bookingId,
    required List<BookingPhoto> photos,
  }) async =>
      const [];
}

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

  final appointment = DateTime.now().add(const Duration(days: 2, hours: 3));

  OfferingModel quoteOffering({
    required String id,
    required String providerId,
    required String providerName,
    required ProviderType providerType,
  }) {
    return OfferingModel(
      id: id,
      providerId: providerId,
      providerName: providerName,
      providerType: providerType,
      categoryId: 'cat-ac',
      categoryName: 'Air Conditioner Repair & Care',
      title: 'Inverter PCB Diagnosis',
      description: 'Inspect inverter board and quote repair.',
      pricingMode: OfferingPricingMode.quoteRequired,
    );
  }

  Future<(BookingModel, String)> runQuoteToBookingFlow({
    required FirestoreQuoteService quotes,
    required FirestoreBookingService bookings,
    required String providerId,
    required String providerName,
    required ProviderType providerType,
  }) async {
    final offering = quoteOffering(
      id: 'off-$providerId',
      providerId: providerId,
      providerName: providerName,
      providerType: providerType,
    );
    final createdQuote = await quotes.createQuoteRequest(
      QuoteRequestInput(
        offering: offering,
        providerId: providerId,
        providerName: providerName,
        customerId: _homeowner.id,
        customerName: _homeowner.fullName,
        description: 'Outdoor inverter unit shows error E5 after rain.',
      ),
    );
    await quotes.submitQuotePrice(
      quoteId: createdQuote.id,
      providerId: providerId,
      price: 85.0,
    );
    await quotes.approveQuote(
      quoteId: createdQuote.id,
      customerId: _homeowner.id,
    );
    final booking = await bookings.createQuoteBooking(
      QuoteBookingRequest(
        quoteId: createdQuote.id,
        customerId: _homeowner.id,
        address: 'House 12, St. 271, Phnom Penh',
        preferredDateTime: appointment,
      ),
    );
    return (booking, createdQuote.id);
  }

  Widget buildApp({
    required _SwitchableAuth Function() authFactory,
    required FirestoreQuoteService quoteService,
    required FirestoreBookingService bookingService,
  }) {
    return ProviderScope(
      key: UniqueKey(),
      overrides: [
        authProvider.overrideWith(authFactory),
        quoteServiceProvider.overrideWithValue(quoteService),
        bookingServiceProvider.overrideWithValue(bookingService),
        providerServiceProvider.overrideWithValue(
          ProviderService(initialProviders: const []),
        ),
      ],
      child: Consumer(
        builder: (_, ref, __) => MaterialApp.router(
          routerConfig: ref.watch(appRouterProvider),
          theme: AppTheme.lightTheme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
  }

  group('SCRUM-200: Seeded provider sees and confirms quote-backed bookings', () {
    testWidgets(
        'verified seeded independent provider sees, confirms, and keeps quote booking in active work',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final firestore = FakeFirebaseFirestore();
      final quoteService = FirestoreQuoteService(
        firestore: firestore,
        photoUploader: _FakePhotoUploader(),
      );
      final bookingService = FirestoreBookingService(
        firestore: firestore,
        photoUploader: _FakePhotoUploader(),
      );

      final (pendingBooking, quoteId) = await runQuoteToBookingFlow(
        quotes: quoteService,
        bookings: bookingService,
        providerId: 'prov-virak-ac',
        providerName: 'Virak Chan',
        providerType: ProviderType.independent,
      );

      final auth = _SwitchableAuth(_seededTechAccount);
      await tester.pumpWidget(
        buildApp(
          authFactory: () => auth,
          quoteService: quoteService,
          bookingService: bookingService,
        ),
      );
      await tester.pump(const Duration(milliseconds: 2500));
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const Key('provider_incoming_requests_button')),
      );
      await tester.pumpAndSettle();

      expect(find.byType(IncomingBookingScreen), findsOneWidget);
      expect(find.text('Inverter PCB Diagnosis'), findsOneWidget);

      await tester.tap(find.text('Inverter PCB Diagnosis'));
      await tester.pumpAndSettle();

      expect(find.byType(ProviderBookingDetailScreen), findsOneWidget);
      expect(
        find.byKey(const Key('provider_confirm_booking_button')),
        findsOneWidget,
      );

      await tester.tap(
        find.byKey(const Key('provider_confirm_booking_button')),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('provider_booking_confirmed_notice')),
        findsOneWidget,
      );
      expect(find.text('\$85.00'), findsOneWidget);

      final savedDoc =
          await firestore.collection('bookings').doc(pendingBooking.id).get();
      final saved = savedDoc.data()!;
      expect(saved['status'], equals(BookingStatus.confirmed.value));
      expect(saved['providerId'], equals('prov-virak-ac'));
      expect(saved['quoteId'], equals(quoteId));
      expect((saved['totalPrice'] as num).toDouble(), equals(85.0));
      expect(saved['confirmedBy'], equals(_seededTechAccount.id));

      final router = GoRouter.of(tester.element(find.byType(Scaffold).first));
      router.go(AppRole.independentProvider.homeRoute);
      await tester.pumpAndSettle();
      expect(find.text('Inverter PCB Diagnosis'), findsOneWidget);
    });

    testWidgets(
        'verified seeded company provider sees and confirms its quote booking',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final firestore = FakeFirebaseFirestore();
      final quoteService = FirestoreQuoteService(
        firestore: firestore,
        photoUploader: _FakePhotoUploader(),
      );
      final bookingService = FirestoreBookingService(
        firestore: firestore,
        photoUploader: _FakePhotoUploader(),
      );

      final (pendingBooking, quoteId) = await runQuoteToBookingFlow(
        quotes: quoteService,
        bookings: bookingService,
        providerId: 'prov-fixco-company',
        providerName: 'Phnom Penh Fix Co.',
        providerType: ProviderType.company,
      );

      await tester.pumpWidget(
        buildApp(
          authFactory: () => _SwitchableAuth(_seededCompanyAccount),
          quoteService: quoteService,
          bookingService: bookingService,
        ),
      );
      await tester.pump(const Duration(milliseconds: 2500));
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const Key('provider_incoming_requests_button')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Inverter PCB Diagnosis'), findsOneWidget);

      await tester.tap(find.text('Inverter PCB Diagnosis'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const Key('provider_confirm_booking_button')),
      );
      await tester.pumpAndSettle();

      final savedDoc =
          await firestore.collection('bookings').doc(pendingBooking.id).get();
      expect(savedDoc.data()?['status'], equals(BookingStatus.confirmed.value));
      expect(savedDoc.data()?['providerId'], equals('prov-fixco-company'));
      expect(savedDoc.data()?['quoteId'], equals(quoteId));
      expect(
        (savedDoc.data()?['totalPrice'] as num).toDouble(),
        equals(85.0),
      );
      expect(savedDoc.data()?['confirmedBy'], equals(_seededCompanyAccount.id));
    });

    testWidgets(
        'standard provider path works and unrelated provider is denied access',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final firestore = FakeFirebaseFirestore();
      final quoteService = FirestoreQuoteService(
        firestore: firestore,
        photoUploader: _FakePhotoUploader(),
      );
      final bookingService = FirestoreBookingService(
        firestore: firestore,
        photoUploader: _FakePhotoUploader(),
      );

      final (stdBooking, stdQuoteId) = await runQuoteToBookingFlow(
        quotes: quoteService,
        bookings: bookingService,
        providerId: _standardProviderAccount.id,
        providerName: _standardProviderAccount.fullName,
        providerType: ProviderType.independent,
      );

      await tester.pumpWidget(
        buildApp(
          authFactory: () => _SwitchableAuth(_unrelatedProviderAccount),
          quoteService: quoteService,
          bookingService: bookingService,
        ),
      );
      await tester.pump(const Duration(milliseconds: 2500));
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const Key('provider_incoming_requests_button')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Inverter PCB Diagnosis'), findsNothing);

      final unrelatedRouter =
          GoRouter.of(tester.element(find.byType(Scaffold).first));
      unrelatedRouter.go('${IncomingBookingScreen.path}/${stdBooking.id}');
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('provider_confirm_booking_button')),
        findsNothing,
      );

      await tester.pumpWidget(
        buildApp(
          authFactory: () => _SwitchableAuth(_standardProviderAccount),
          quoteService: quoteService,
          bookingService: bookingService,
        ),
      );
      await tester.pump(const Duration(milliseconds: 2500));
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const Key('provider_incoming_requests_button')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Inverter PCB Diagnosis'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const Key('provider_confirm_booking_button')),
      );
      await tester.pumpAndSettle();

      final savedDoc =
          await firestore.collection('bookings').doc(stdBooking.id).get();
      expect(savedDoc.data()?['status'], equals(BookingStatus.confirmed.value));
      expect(savedDoc.data()?['quoteId'], equals(stdQuoteId));
      expect(
        (savedDoc.data()?['totalPrice'] as num).toDouble(),
        equals(85.0),
      );
    });
  });
}
