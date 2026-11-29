import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_pilot/core/auth/auth_provider.dart';
import 'package:service_pilot/core/auth/auth_state.dart';
import 'package:service_pilot/core/constants/app_roles.dart';
import 'package:service_pilot/features/admin/screens/admin_add_category_screen.dart';
import 'package:service_pilot/features/admin/screens/admin_category_list_screen.dart';
import 'package:service_pilot/features/admin/screens/admin_edit_category_screen.dart';
import 'package:service_pilot/features/admin/screens/admin_support_lookup_screen.dart';
import 'package:service_pilot/features/admin/screens/provider_review_screen.dart';
import 'package:service_pilot/features/admin/screens/admin_pending_providers_screen.dart';
import 'package:service_pilot/features/auth/screens/splash_screen.dart';
import 'package:service_pilot/features/auth/screens/role_select_screen.dart';
import 'package:service_pilot/features/auth/screens/login_screen.dart';
import 'package:service_pilot/features/auth/screens/register_customer_screen.dart';
import 'package:service_pilot/features/auth/screens/register_technician_screen.dart';
import 'package:service_pilot/features/auth/screens/register_company_screen.dart';
import 'package:service_pilot/features/auth/screens/technician_activation_screen.dart';
import 'package:service_pilot/features/auth/screens/forgot_password_screen.dart';
import 'package:service_pilot/features/auth/screens/reset_password_screen.dart';
import 'package:service_pilot/features/bookings/models/booking_model.dart';
import 'package:service_pilot/features/bookings/screens/booking_confirmation_screen.dart';
import 'package:service_pilot/features/bookings/screens/booking_history_screen.dart';
import 'package:service_pilot/features/bookings/screens/booking_tracking_screen.dart';
import 'package:service_pilot/features/bookings/screens/create_booking_screen.dart';
import 'package:service_pilot/features/bookings/screens/incoming_booking_screen.dart';
import 'package:service_pilot/features/bookings/screens/location_picker_screen.dart';
import 'package:service_pilot/features/bookings/screens/provider_booking_detail_screen.dart';
import 'package:service_pilot/features/bookings/screens/provider_service_history_screen.dart';
import 'package:service_pilot/features/bookings/screens/technician_job_detail_screen.dart';
import 'package:service_pilot/features/cart/screens/cart_checkout_screen.dart';
import 'package:service_pilot/features/cart/screens/cart_screen.dart';
import 'package:service_pilot/features/providers/models/provider_model.dart';
import 'package:service_pilot/features/providers/screens/company_profile_edit_screen.dart';
import 'package:service_pilot/features/providers/screens/provider_detail_screen.dart';
import 'package:service_pilot/features/providers/screens/provider_list_screen.dart';
import 'package:service_pilot/features/providers/screens/technician_profile_edit_screen.dart';
import 'package:service_pilot/features/quotes/models/quote_request_model.dart';
import 'package:service_pilot/features/quotes/screens/create_quote_request_screen.dart';
import 'package:service_pilot/features/quotes/screens/provider_quote_detail_screen.dart';
import 'package:service_pilot/features/quotes/screens/quote_booking_screen.dart';
import 'package:service_pilot/features/quotes/screens/quote_request_confirmation_screen.dart';
import 'package:service_pilot/features/quotes/screens/quote_request_detail_screen.dart';
import 'package:service_pilot/features/services/models/category_model.dart';
import 'package:service_pilot/features/services/models/offering_model.dart';
import 'package:service_pilot/features/services/screens/categories_screen.dart';
import 'package:service_pilot/features/services/screens/create_offering_screen.dart';
import 'package:service_pilot/shared/home/customer_home.dart';
import 'package:service_pilot/shared/home/technician_home.dart';
import 'package:service_pilot/shared/home/company_home.dart';
import 'package:service_pilot/shared/home/company_technician_home.dart';
import 'package:service_pilot/shared/home/admin_home.dart';

/// Provides the [GoRouter] instance to the widget tree.
///
/// The router uses the current [AuthState] to guard home routes and
/// redirect unauthenticated users to `/login`.
final appRouterProvider = Provider<GoRouter>((ref) {
  // Listen to auth state changes for redirect logic.
  final authNotifier = ValueNotifier<AuthState>(ref.read(authProvider));
  ref.listen<AuthState>(authProvider, (_, next) {
    authNotifier.value = next;
  });

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: authNotifier,

    // ── Redirect guard ────────────────────────────────────────────────────
    redirect: (BuildContext context, GoRouterState state) {
      final authState = authNotifier.value;
      final isAuthenticated = authState is AuthStateAuthenticated;
      final isGoingToAdmin = state.matchedLocation.startsWith('/home/admin') ||
          state.matchedLocation.startsWith('/admin');
      final isGoingToBookingInbox =
          state.matchedLocation.startsWith(IncomingBookingScreen.path) ||
          state.matchedLocation.startsWith('/provider/bookings') ||
          state.matchedLocation.startsWith('/provider/quotes');
      final isGoingToTechnicianJobs =
          state.matchedLocation.startsWith('/technician/jobs');
      final isGoingToHome = state.matchedLocation.startsWith('/home') ||
          state.matchedLocation.startsWith('/categories') ||
          state.matchedLocation.startsWith('/providers') ||
          state.matchedLocation.startsWith('/bookings') ||
          state.matchedLocation.startsWith('/quotes') ||
          state.matchedLocation.startsWith('/offerings') ||
          state.matchedLocation.startsWith(CartScreen.path) ||
          isGoingToBookingInbox ||
          isGoingToTechnicianJobs ||
          isGoingToAdmin;
      final isGoingToLogin = state.matchedLocation == '/login';
      final isGoingToSplash = state.matchedLocation == '/splash';

      // Let the splash screen handle its own routing.
      if (isGoingToSplash) return null;

      // Unauthenticated users cannot access home, category, booking, or admin screens.
      if (!isAuthenticated && isGoingToHome) return '/login';

      if (isAuthenticated &&
          isGoingToBookingInbox &&
          !authState.user.canViewBookingInbox) {
        return authState.user.role.homeRoute;
      }

      // Only company technicians have assigned jobs (TECHJOB-1 / SCRUM-100).
      if (isAuthenticated &&
          isGoingToTechnicianJobs &&
          !authState.user.isCompanyTechnician) {
        return authState.user.role.homeRoute;
      }

      // Only homeowners have a cart (CART-2 / SCRUM-81).
      if (isAuthenticated &&
          state.matchedLocation.startsWith(CartScreen.path) &&
          !authState.user.isHomeowner) {
        return authState.user.role.homeRoute;
      }

      // Non-admin authenticated users cannot access Platform Admin routes (SCRUM-94 / ADM-2).
      if (isAuthenticated && isGoingToAdmin && !authState.user.isAdmin) {
        return authState.user.role.homeRoute;
      }
      if (isAuthenticated &&
          (state.matchedLocation == AdminSupportLookupScreen.accountPath ||
              state.matchedLocation == AdminSupportLookupScreen.bookingPath ||
              state.matchedLocation.startsWith(AdminCategoryListScreen.path)) &&
          !authState.user.isActive) {
        return authState.user.role.homeRoute;
      }

      if (isAuthenticated &&
          state.matchedLocation == '/home/company/profile' &&
          (!authState.user.isCompany || authState.user.isSuspended)) {
        return authState.user.role.homeRoute;
      }

      if (isAuthenticated &&
          state.matchedLocation == '/home/technician/profile' &&
          (!authState.user.isIndependentTechnician || authState.user.isSuspended)) {
        return authState.user.role.homeRoute;
      }

      // Authenticated users are redirected away from /login to their home.
      if (isAuthenticated && isGoingToLogin) {
        return (authState).user.role.homeRoute;
      }

      // Restrict /offerings to providers, companies and administrators.
      if (isAuthenticated && state.matchedLocation.startsWith('/offerings')) {
        final role = (authState).user.role;
        if (role != AppRole.independentProvider &&
            role != AppRole.company &&
            role != AppRole.admin) {
          return role.homeRoute;
        }
      }

      return null; // No redirect needed.
    },

    // ── Routes ────────────────────────────────────────────────────────────
    routes: [
      GoRoute(
        path: '/splash',
        builder: (_, __) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: '/role-select',
        builder: (_, __) => const RoleSelectScreen(),
      ),
      GoRoute(
        path: '/register/customer',
        builder: (_, __) => const RegisterCustomerScreen(),
      ),
      GoRoute(
        path: '/register/technician',
        builder: (_, __) => const RegisterTechnicianScreen(),
      ),
      GoRoute(
        path: '/register/company',
        builder: (_, __) => const RegisterCompanyScreen(),
      ),
      GoRoute(
        path: '/activate',
        builder: (_, state) {
          final token = state.uri.queryParameters['token'] ?? '';
          final email = state.uri.queryParameters['email'];
          final company = state.uri.queryParameters['company'];
          return TechnicianActivationScreen(
            token: token,
            email: email,
            companyName: company,
          );
        },
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (_, __) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/reset-password',
        builder: (_, state) {
          final token = state.uri.queryParameters['token'] ?? '';
          return ResetPasswordScreen(token: token);
        },
      ),

      // ── Categories & Services (US-09) ──────────────────────────────────
      GoRoute(
        path: '/categories',
        builder: (_, __) => const CategoriesScreen(),
      ),
      GoRoute(
        path: '/offerings/create',
        builder: (_, state) {
          final categoryId = state.uri.queryParameters['categoryId'];
          final providerId = state.uri.queryParameters['providerId'];
          return CreateOfferingScreen(
            initialCategoryId: categoryId,
            initialProviderId: providerId,
          );
        },
      ),
      GoRoute(
        path: '/offerings/:offeringId/edit',
        builder: (_, state) =>
            EditOfferingScreen(offeringId: state.pathParameters['offeringId']!),
      ),
      GoRoute(
        path: '/categories/:categoryId/providers',
        builder: (_, state) {
          final categoryId = state.pathParameters['categoryId'] ?? '';
          final category = state.extra as CategoryModel?;
          return ProviderListScreen(
            categoryId: categoryId,
            category: category,
          );
        },
      ),
      // ── Cart review (CART-2 / SCRUM-81) ───────────────────────────────
      GoRoute(
        path: CartScreen.path,
        builder: (_, __) => const CartScreen(),
      ),
      // ── Cart checkout (CART-3 / SCRUM-82) ─────────────────────────────
      GoRoute(
        path: CartScreen.checkoutPath,
        builder: (_, __) => const CartCheckoutScreen(),
      ),
      // ── Provider Details & Profiles (US-11) ───────────────────────────
      GoRoute(
        path: '/providers/:providerId',
        builder: (_, state) {
          final providerId = state.pathParameters['providerId'] ?? '';
          final provider = state.extra as ProviderModel?;
          return ProviderDetailScreen(
            providerId: providerId,
            initialProvider: provider,
          );
        },
      ),
      GoRoute(
        path: '/providers/:providerId/quote',
        builder: (_, state) {
          final providerId = state.pathParameters['providerId'] ?? '';
          final offeringId = state.uri.queryParameters['offeringId'] ?? '';
          final extra = state.extra;
          final args = extra is QuoteRequestRouteArgs ? extra : null;
          return CreateQuoteRequestScreen(
            providerId: providerId,
            offeringId: offeringId,
            initialProvider:
                args?.provider ?? (extra is ProviderModel ? extra : null),
            initialOffering:
                args?.offering ?? (extra is OfferingModel ? extra : null),
          );
        },
      ),
      GoRoute(
        path: '/quotes/:quoteId/sent',
        builder: (_, state) {
          final quoteId = state.pathParameters['quoteId'] ?? '';
          final quote = state.extra as QuoteRequestModel?;
          return QuoteRequestConfirmationScreen(
            quoteId: quoteId,
            quote: quote,
          );
        },
      ),
      // ── Book a time with an approved quote (QUOTE-5 / SCRUM-87) ───────
      GoRoute(
        path: '/quotes/:quoteId/book',
        builder: (_, state) => QuoteBookingScreen(
          quoteId: state.pathParameters['quoteId'] ?? '',
          initialQuote: state.extra as QuoteRequestModel?,
        ),
      ),
      GoRoute(
        path: '/quotes/:quoteId',
        builder: (_, state) {
          final quoteId = state.pathParameters['quoteId'] ?? '';
          final quote = state.extra as QuoteRequestModel?;
          return QuoteRequestDetailScreen(
            quoteId: quoteId,
            initialQuote: quote,
          );
        },
      ),
      // ── Booking request (US-12 / OFFER-2) ─────────────────────────────
      GoRoute(
        path: '/providers/:providerId/book',
        builder: (_, state) {
          final providerId = state.pathParameters['providerId'] ?? '';
          final provider = state.extra as ProviderModel?;
          final serviceTitle = state.uri.queryParameters['serviceTitle'];
          final offeringId = state.uri.queryParameters['offeringId'];
          final isQuoteRequired =
              state.uri.queryParameters['pricingMode'] == 'quoteRequired';
          return CreateBookingScreen(
            providerId: providerId,
            initialProvider: provider,
            initialServiceTitle: serviceTitle,
            initialOfferingId: offeringId,
            isQuoteRequired: isQuoteRequired,
          );
        },
      ),
      GoRoute(
        path: '/providers/:providerId/book/location',
        builder: (_, state) => LocationPickerScreen(
          initial: state.extra as LatLng?,
        ),
      ),
      GoRoute(
        path: '/bookings/:bookingId/sent',
        builder: (_, state) {
          final bookingId = state.pathParameters['bookingId'] ?? '';
          final booking = state.extra as BookingModel?;
          return BookingConfirmationScreen(
            bookingId: bookingId,
            booking: booking,
          );
        },
      ),
      // ── Provider Booking History & Confirmation (BOOK-2 / BOOK-5) ─────
      GoRoute(
        path: ProviderServiceHistoryScreen.path,
        builder: (_, __) => const ProviderServiceHistoryScreen(),
      ),
      GoRoute(
        path: '/provider/bookings/:bookingId',
        builder: (_, state) => ProviderBookingDetailScreen(
          bookingId: state.pathParameters['bookingId']!,
        ),
      ),
      // ── Technician job detail (TECHJOB-1 / SCRUM-100) ───────────────────
      GoRoute(
        path: TechnicianJobDetailScreen.path,
        builder: (_, state) => TechnicianJobDetailScreen(
          bookingId: state.pathParameters['bookingId']!,
        ),
      ),
      // ── Provider quote inbox detail ─────────────────────────────────────
      GoRoute(
        path: '/provider/quotes/:quoteId',
        builder: (_, state) => ProviderQuoteDetailScreen(
          quoteId: state.pathParameters['quoteId']!,
        ),
      ),

      // ── Booking History (US-15 / SCRUM-46) ────────────────────────────
      GoRoute(
        path: '/bookings/history',
        builder: (_, __) => const BookingHistoryScreen(),
      ),

      GoRoute(
        path: IncomingBookingScreen.path,
        builder: (_, __) => const IncomingBookingScreen(),
        routes: [
          GoRoute(
            path: IncomingBookingScreen.historySegment,
            builder: (_, __) => const IncomingBookingScreen(showDeclined: true),
          ),
          GoRoute(
            path: ':bookingId',
            builder: (_, state) => ProviderBookingDetailScreen(
              bookingId: state.pathParameters['bookingId']!,
            ),
          ),
        ],
      ),

      // ── Bookings & Cancellation (US-13 / US-14) ───────────────────────
      GoRoute(
        path: '/bookings/:bookingId',
        builder: (_, state) {
          final bookingId = state.pathParameters['bookingId'] ?? '';
          final booking = state.extra as BookingModel?;
          return BookingTrackingScreen(
            bookingId: bookingId,
            initialBooking: booking,
          );
        },
      ),

      // ── Admin: Pending Provider Applications (ADM-1 / SCRUM-93) ───────
      GoRoute(
        path: '/admin/providers/pending',
        builder: (_, __) => const AdminPendingProvidersScreen(),
      ),
      GoRoute(
        path: AdminSupportLookupScreen.accountPath,
        builder: (_, __) => const AdminSupportLookupScreen.account(),
      ),
      GoRoute(
        path: AdminSupportLookupScreen.bookingPath,
        builder: (_, __) => const AdminSupportLookupScreen.booking(),
      ),
      GoRoute(
        path: AdminAddCategoryScreen.path,
        builder: (_, __) => const AdminAddCategoryScreen(),
      ),
      GoRoute(
        path: AdminCategoryListScreen.path,
        builder: (_, __) => const AdminCategoryListScreen(),
      ),
      GoRoute(
        path: AdminEditCategoryScreen.routePath,
        builder: (_, state) => AdminEditCategoryScreen(
          categoryId: state.pathParameters['categoryId']!,
        ),
      ),

      // ── Protected home routes ─────────────────────────────────────────
      GoRoute(
        path: '/home/customer',
        builder: (_, __) => const CustomerHome(),
      ),
      GoRoute(
        path: '/home/technician',
        builder: (_, __) => const TechnicianHome(),
        routes: [
          GoRoute(
            path: 'profile',
            builder: (_, __) => const TechnicianProfileEditScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/home/company',
        builder: (_, __) => const CompanyHome(),
        routes: [
          GoRoute(
            path: 'profile',
            builder: (_, __) => const CompanyProfileEditScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/home/company-technician',
        builder: (_, __) => const CompanyTechnicianHome(),
      ),
      GoRoute(
        path: '/home/admin',
        builder: (_, __) => const AdminHome(),
      ),
      GoRoute(
        path: '/admin/providers/:providerId',
        builder: (_, state) {
          final providerId = state.pathParameters['providerId'] ?? '';
          final provider = state.extra as ProviderModel?;
          return ProviderReviewScreen(
            providerId: providerId,
            initialProvider: provider,
          );
        },
      ),
    ],
  );
});
