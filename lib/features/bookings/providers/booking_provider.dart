import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_pilot/core/auth/auth_provider.dart';
import 'package:service_pilot/features/bookings/models/booking_model.dart';
import 'package:service_pilot/features/bookings/models/incoming_booking_request.dart';
import 'package:service_pilot/features/bookings/models/provider_service_record.dart';
import 'package:service_pilot/features/bookings/models/technician_job.dart';
import 'package:service_pilot/features/bookings/services/booking_service.dart';
import 'package:service_pilot/features/bookings/services/firestore_booking_service.dart';
import 'package:service_pilot/features/providers/providers/provider_provider.dart';
import 'package:service_pilot/features/quotes/providers/quote_provider.dart';
import 'package:service_pilot/features/quotes/services/quote_service.dart';

/// Resolves the active customer ID from authentication state, falling back
/// to [BookingService.defaultCustomerId] in standalone widget tests.
final activeCustomerIdProvider = Provider<String>((ref) {
  final user = ref.watch(currentUserProvider);
  return user?.id ?? BookingService.defaultCustomerId;
});

/// Provides the active [IBookingService] instance.
///
/// The running app saves bookings in Firestore (US-12 Definition of Done).
/// When Firebase is not initialised, as in widget tests, it falls back to the
/// in-memory [BookingService] and its sample bookings.
final bookingServiceProvider = Provider<IBookingService>((ref) {
  if (Firebase.apps.isNotEmpty) {
    return FirestoreBookingService();
  }
  final customerId = ref.watch(activeCustomerIdProvider);
  final quotes = ref.watch(quoteServiceProvider);
  return BookingService(
    customerId: customerId,
    // QUOTE-5: book approved quotes from the in-memory quote store.
    findQuote: quotes.getQuoteRequestById,
    onQuoteBooked: quotes is InMemoryQuoteService ? quotes.linkBooking : null,
  );
});

/// Fetches all repair bookings belonging to the active customer.
final customerBookingsProvider =
    FutureProvider.autoDispose<List<BookingModel>>((ref) async {
  final service = ref.watch(bookingServiceProvider);
  final customerId = ref.watch(activeCustomerIdProvider);
  return service.getCustomerBookings(customerId);
});

String? _bookingInboxProviderId(Ref ref) {
  final user = ref.watch(currentUserProvider);
  if (user?.canViewBookingInbox != true) return null;
  final providerId = ref.watch(currentProviderIdProvider);
  return providerId.isEmpty ? null : providerId;
}

final incomingBookingRequestsProvider =
    FutureProvider.autoDispose<List<IncomingBookingRequest>>((ref) async {
  final providerId = _bookingInboxProviderId(ref);
  if (providerId == null) return const [];
  return ref.watch(bookingServiceProvider).getIncomingRequests(providerId);
});

final incomingBookingRequestProvider =
    FutureProvider.autoDispose.family<IncomingBookingRequest?, String>((
  ref,
  bookingId,
) async {
  final providerId = _bookingInboxProviderId(ref);
  if (providerId == null) return null;
  return ref
      .watch(bookingServiceProvider)
      .getIncomingRequest(providerId, bookingId);
});

final declinedBookingRequestsProvider =
    FutureProvider.autoDispose<List<IncomingBookingRequest>>((ref) {
  final providerId = _bookingInboxProviderId(ref);
  if (providerId == null) return const [];
  return ref.watch(bookingServiceProvider).getDeclinedRequests(providerId);
});

final declinedBookingRequestProvider =
    FutureProvider.autoDispose.family<IncomingBookingRequest?, String>((
  ref,
  bookingId,
) {
  final providerId = _bookingInboxProviderId(ref);
  if (providerId == null) return null;
  return ref
      .watch(bookingServiceProvider)
      .getDeclinedRequest(providerId, bookingId);
});

/// Fetches a single booking by its unique ID.
final bookingDetailProvider =
    FutureProvider.autoDispose.family<BookingModel?, String>((
  ref,
  bookingId,
) async {
  final service = ref.watch(bookingServiceProvider);
  return service.getBookingById(bookingId);
});

/// Emits live updates whenever the booking status changes in Firestore or in-memory.
///
/// Implements US-13 (SCRUM-44) AC #3 and DoD #2.
final liveBookingDetailProvider =
    StreamProvider.autoDispose.family<BookingModel?, String>((
  ref,
  bookingId,
) {
  final service = ref.watch(bookingServiceProvider);
  return service.watchBookingById(bookingId);
});

/// Fetches all repair bookings addressed to [providerId] (BOOK-2 / SCRUM-104).
final providerBookingsProvider =
    FutureProvider.autoDispose.family<List<BookingModel>, String>((
  ref,
  providerId,
) async {
  final service = ref.watch(bookingServiceProvider);
  return service.getProviderBookings(providerId);
});

/// Emits live updates for all bookings addressed to [providerId].
final liveProviderBookingsProvider =
    StreamProvider.autoDispose.family<List<BookingModel>, String>((
  ref,
  providerId,
) {
  final service = ref.watch(bookingServiceProvider);
  return service.watchProviderBookings(providerId);
});

/// Fetches active appointments and ongoing jobs (`Confirmed`, `Assigned`,
/// `In Progress`) addressed to [providerId] (BOOK-4 / SCRUM-89).
final providerActiveBookingsProvider =
    FutureProvider.autoDispose.family<List<BookingModel>, String>((
  ref,
  providerId,
) async {
  final service = ref.watch(bookingServiceProvider);
  return service.getProviderActiveBookings(providerId);
});

/// Emits live updates for active appointments and ongoing jobs addressed to
/// [providerId] (BOOK-4 / SCRUM-89).
final liveProviderActiveBookingsProvider =
    StreamProvider.autoDispose.family<List<BookingModel>, String>((
  ref,
  providerId,
) {
  final service = ref.watch(bookingServiceProvider);
  return service.watchProviderActiveBookings(providerId);
});

/// Fetches Completed, Cancelled, and Declined service records owned by the
/// currently signed-in provider account (BOOK-5 / SCRUM-90).
final providerServiceRecordsProvider =
    FutureProvider.autoDispose<List<ProviderServiceRecord>>((ref) async {
  final providerId = _bookingInboxProviderId(ref);
  if (providerId == null) return const [];
  return ref.watch(bookingServiceProvider).getProviderServiceRecords(providerId);
});

/// Live jobs assigned to the signed-in company technician
/// (TECHJOB-1 / SCRUM-100). Anyone else gets an empty list.
final technicianJobsProvider =
    StreamProvider.autoDispose<List<TechnicianJob>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null || !user.canViewAssignedJobs) {
    return Stream.value(const []);
  }
  return ref.watch(bookingServiceProvider).watchTechnicianJobs(
        technicianId: user.id,
        companyId: user.companyId!,
      );
});

/// One job of the signed-in company technician, or `null` when [bookingId]
/// is not an active job assigned to them (TECHJOB-1 / SCRUM-100).
final technicianJobProvider =
    StreamProvider.autoDispose.family<TechnicianJob?, String>((
  ref,
  bookingId,
) {
  final user = ref.watch(currentUserProvider);
  if (user == null || !user.canViewAssignedJobs) {
    return Stream.value(null);
  }
  return ref.watch(bookingServiceProvider).watchTechnicianJob(
        technicianId: user.id,
        companyId: user.companyId!,
        bookingId: bookingId,
      );
});
