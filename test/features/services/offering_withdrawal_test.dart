import 'package:flutter_test/flutter_test.dart';
import 'package:service_pilot/features/providers/models/provider_model.dart';
import 'package:service_pilot/features/services/models/offering_model.dart';
import 'package:service_pilot/features/services/services/offering_service.dart';

void main() {
  const providerId = 'prov-virak-ac';
  const otherProviderId = 'prov-outsider-999';

  OfferingModel buildOffering({
    String id = 'offering-1',
    String provider = providerId,
    bool isActive = true,
  }) {
    return OfferingModel(
      id: id,
      providerId: provider,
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
  }

  group('SCRUM-79 / OFFER-4: withdraw a service listing', () {
    test('owner withdraws a live listing and it leaves the customer catalog', () async {
      final service = OfferingService(
        initialOfferings: [buildOffering()],
      );

      final withdrawn = await service.withdrawOffering(
        offeringId: 'offering-1',
        providerId: providerId,
      );

      expect(withdrawn.isActive, isFalse);
      expect(withdrawn.updatedAt, isNotNull);

      // Customer surfaces ask for active listings only.
      expect(await service.getOfferings(), isEmpty);
      expect(await service.getOfferings(categoryId: 'cat-ac'), isEmpty);

      // The owner dashboard still sees it so it can be restored.
      final managed = await service.getOfferings(
        providerId: providerId,
        activeOnly: false,
      );
      expect(managed, hasLength(1));
      expect(managed.single.isActive, isFalse);
    });

    test('another provider cannot withdraw the listing', () async {
      final service = OfferingService(initialOfferings: [buildOffering()]);

      await expectLater(
        service.withdrawOffering(
          offeringId: 'offering-1',
          providerId: otherProviderId,
        ),
        throwsA(isA<UnauthorizedOfferingAvailabilityException>()),
      );

      expect(
        (await service.getOfferingById('offering-1'))?.isActive,
        isTrue,
      );
    });

    test('withdrawing an already withdrawn listing is rejected', () async {
      final service = OfferingService(
        initialOfferings: [buildOffering(isActive: false)],
      );

      await expectLater(
        service.withdrawOffering(
          offeringId: 'offering-1',
          providerId: providerId,
        ),
        throwsA(isA<InvalidOfferingAvailabilityException>()),
      );
    });

    test('a missing listing is reported, not silently ignored', () async {
      final service = OfferingService(initialOfferings: const []);

      await expectLater(
        service.withdrawOffering(
          offeringId: 'offering-missing',
          providerId: providerId,
        ),
        throwsA(isA<OfferingNotFoundException>()),
      );
    });

    test('the owner can republish a withdrawn listing', () async {
      final service = OfferingService(
        initialOfferings: [buildOffering(isActive: false)],
      );

      final restored = await service.restoreOffering(
        offeringId: 'offering-1',
        providerId: providerId,
      );

      expect(restored.isActive, isTrue);
      expect(await service.getOfferings(categoryId: 'cat-ac'), hasLength(1));
    });

    test('another provider cannot republish the listing', () async {
      final service = OfferingService(
        initialOfferings: [buildOffering(isActive: false)],
      );

      await expectLater(
        service.restoreOffering(
          offeringId: 'offering-1',
          providerId: otherProviderId,
        ),
        throwsA(isA<UnauthorizedOfferingAvailabilityException>()),
      );
    });

    test('withdrawn listings keep their identity and content for history', () async {
      final service = OfferingService(initialOfferings: [buildOffering()]);
      final before = await service.getOfferingById('offering-1');

      await service.withdrawOffering(
        offeringId: 'offering-1',
        providerId: providerId,
      );

      final after = await service.getOfferingById('offering-1');
      expect(after?.id, before?.id);
      expect(after?.title, before?.title);
      expect(after?.price, before?.price);
    });

    test('customer lookups by id still resolve the record itself', () async {
      final service = OfferingService(initialOfferings: [buildOffering()]);
      await service.withdrawOffering(
        offeringId: 'offering-1',
        providerId: providerId,
      );

      // The record is not deleted; callers that need availability check isActive.
      expect(await service.getOfferingById('offering-1'), isNotNull);
      expect((await service.getOfferingById('offering-1'))?.isActive, isFalse);
    });
  });
}
