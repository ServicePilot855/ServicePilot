import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_pilot/core/auth/auth_provider.dart';
import 'package:service_pilot/features/providers/providers/provider_provider.dart';
import 'package:service_pilot/features/services/models/offering_model.dart';
import 'package:service_pilot/features/services/services/firestore_offering_service.dart';
import 'package:service_pilot/features/services/services/offering_service.dart';

/// Provides the active [IOfferingService] instance.
final offeringServiceProvider = Provider<IOfferingService>((ref) {
  return FirestoreOfferingService();
});

final offeringEditorProviderId = Provider<String?>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null ||
      user.isSuspended ||
      !(user.isCompany || user.isIndependentTechnician)) {
    return null;
  }
  final id = ref.watch(currentProviderIdProvider);
  if (id.isEmpty ||
      (user.isCompany && user.companyId != null && user.companyId != id)) {
    return null;
  }
  return id;
});

/// Fetches offerings for a specific provider.
final offeringsByProviderProvider =
    FutureProvider.family<List<OfferingModel>, String>((ref, providerId) async {
  final service = ref.watch(offeringServiceProvider);
  return service.getOfferings(providerId: providerId);
});

/// Fetches every offering the provider manages, including withdrawn ones, for
/// the owner dashboard (OFFER-4 / SCRUM-79). Customer surfaces keep using
/// [offeringsByProviderProvider], which only returns live listings.
final manageableOfferingsProvider =
    FutureProvider.family<List<OfferingModel>, String>((ref, providerId) async {
  final service = ref.watch(offeringServiceProvider);
  return service.getOfferings(providerId: providerId, activeOnly: false);
});

/// Fetches offerings under a specific service category.
final offeringsByCategoryProvider =
    FutureProvider.family<List<OfferingModel>, String>((ref, categoryId) async {
  final service = ref.watch(offeringServiceProvider);
  return service.getOfferings(categoryId: categoryId);
});

/// Fetches single offering details by ID.
final offeringDetailProvider =
    FutureProvider.family<OfferingModel?, String>((ref, offeringId) async {
  final service = ref.watch(offeringServiceProvider);
  return service.getOfferingById(offeringId);
});

/// Live offerings shown in the scrolling row on the homeowner Home tab,
/// newest first and capped so the row stays short.
final homeOfferingsProvider = FutureProvider<List<OfferingModel>>((ref) async {
  final offerings = await ref.watch(offeringServiceProvider).getOfferings();
  final sorted = [...offerings]..sort((a, b) {
      final left = a.createdAt, right = b.createdAt;
      if (left == null || right == null) return 0;
      return right.compareTo(left);
    });
  return sorted.take(homeOfferingsLimit).toList();
});

/// Most service cards the Home tab shows.
const int homeOfferingsLimit = 10;
