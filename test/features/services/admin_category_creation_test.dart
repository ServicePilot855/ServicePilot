import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:service_pilot/core/constants/app_roles.dart';
import 'package:service_pilot/features/auth/models/user_model.dart';
import 'package:service_pilot/features/services/models/category_model.dart';
import 'package:service_pilot/features/services/services/category_service.dart';
import 'package:service_pilot/features/services/services/firestore_category_service.dart';

const _activeAdmin = UserModel(
  id: 'admin-1',
  fullName: 'Platform Admin',
  email: 'admin@servicepilot.app',
  phoneNumber: '012345678',
  role: AppRole.admin,
  status: 'active',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SCRUM-96 / ADM-4: Category Creation Validation & Persistence', () {
    test('CategoryValidation produces bounded, collision-safe IDs', () {
      expect(
        CategoryValidation.buildUniqueCategoryId(
          '  Pest Control & Termites  ',
          existingIds: const ['cat-ac', 'cat-plumbing'],
        ),
        equals('cat-pest-control-termites'),
      );

      expect(
        CategoryValidation.buildUniqueCategoryId(
          'Pest Control & Termites',
          existingIds: const ['cat-pest-control-termites'],
        ),
        equals('cat-pest-control-termites-2'),
      );

      final khmerId = CategoryValidation.buildUniqueCategoryId(
        'សេវាថែទាំដំបូល',
        existingIds: const [],
        fallbackToken: 'kh-1',
      );
      expect(khmerId, equals('cat-kh-1'));
      expect(khmerId.length, lessThanOrEqualTo(CategoryValidation.maxIdLength));

      final longId = CategoryValidation.buildUniqueCategoryId(
        'A' * 100,
        existingIds: ['cat-${'a' * 40}'],
      );
      expect(longId.length, lessThanOrEqualTo(CategoryValidation.maxIdLength));
    });

    test('CategoryService creates category for active admin and isolates default list', () async {
      final firstService = CategoryService();
      final secondService = CategoryService();

      final created = await firstService.createCategory(
        name: '  Pest Control  ',
        description: '  Termite treatment and rodent proofing.  ',
        iconName: 'cleaning',
        actor: _activeAdmin,
      );

      expect(created.id, equals('cat-pest-control'));
      expect(created.name, equals('Pest Control'));
      expect(created.description, equals('Termite treatment and rodent proofing.'));
      expect(created.iconName, equals('cleaning'));
      expect(created.isActive, isTrue);
      expect(created.providerCount, equals(0));

      final visible = await firstService.getCategories();
      expect(visible.any((c) => c.id == created.id), isTrue);

      final searched = await firstService.searchCategories('termite');
      expect(searched.map((c) => c.id), contains(created.id));

      final secondVisible = await secondService.getCategories();
      expect(secondVisible.any((c) => c.id == created.id), isFalse);
    });

    test('FirestoreCategoryService persists to Firestore and serves discovery', () async {
      final firestore = FakeFirebaseFirestore();
      final service = FirestoreCategoryService(firestore: firestore);

      final created = await service.createCategory(
        name: 'Solar & Inverter',
        description: 'Rooftop panel cleaning and inverter servicing.',
        iconName: 'bolt',
        actor: _activeAdmin,
      );

      final stored =
          await firestore.collection('categories').doc(created.id).get();
      expect(stored.exists, isTrue);
      expect(stored.data()?['name'], equals('Solar & Inverter'));
      expect(
        stored.data()?['description'],
        equals('Rooftop panel cleaning and inverter servicing.'),
      );
      expect(stored.data()?['iconName'], equals('bolt'));
      expect(stored.data()?['isActive'], isTrue);
      expect(stored.data()?['providerCount'], equals(0));

      final catalog = await service.getCategories();
      expect(catalog.map((c) => c.id), contains(created.id));

      final fetched = await service.getCategoryById(created.id);
      expect(fetched, isNotNull);
      expect(fetched!.name, equals('Solar & Inverter'));

      final searchHit = await service.searchCategories('inverter');
      expect(searchHit.map((c) => c.id), contains(created.id));
    });

    test('rejects missing, whitespace-only, overlong, and duplicate inputs', () async {
      final firestore = FakeFirebaseFirestore();
      final service = FirestoreCategoryService(
        firestore: firestore,
        initialCategories: const <CategoryModel>[],
      );

      await expectLater(
        service.createCategory(
          name: '   ',
          description: 'Valid description',
          actor: _activeAdmin,
        ),
        throwsA(isA<InvalidCategoryException>()),
      );

      await expectLater(
        service.createCategory(
          name: 'Valid Name',
          description: '   ',
          actor: _activeAdmin,
        ),
        throwsA(isA<InvalidCategoryException>()),
      );

      await expectLater(
        service.createCategory(
          name: 'N' * 101,
          description: 'Valid description',
          actor: _activeAdmin,
        ),
        throwsA(isA<InvalidCategoryException>()),
      );

      await expectLater(
        service.createCategory(
          name: 'Valid Name',
          description: 'D' * 501,
          actor: _activeAdmin,
        ),
        throwsA(isA<InvalidCategoryException>()),
      );

      await expectLater(
        service.createCategory(
          name: 'Valid Name',
          description: 'Valid description',
          iconName: 'bad/icon',
          actor: _activeAdmin,
        ),
        throwsA(isA<InvalidCategoryException>()),
      );

      final saved = await service.createCategory(
        name: 'Roof Repair',
        description: 'Tile replacement and waterproofing.',
        actor: _activeAdmin,
      );
      expect(saved.id, equals('cat-roof-repair'));

      await expectLater(
        service.createCategory(
          name: '  roof repair  ',
          description: 'Duplicate entry',
          actor: _activeAdmin,
        ),
        throwsA(isA<DuplicateCategoryException>()),
      );

      final allDocs = await firestore.collection('categories').get();
      expect(allDocs.docs, hasLength(1));
    });

    test('denies non-admin and suspended admin requests without writing', () async {
      final firestore = FakeFirebaseFirestore();
      final service = FirestoreCategoryService(firestore: firestore);

      final unauthorizedActors = <UserModel?>[
        null,
        _activeAdmin.copyWith(id: 'homeowner-1', role: AppRole.homeowner),
        _activeAdmin.copyWith(
          id: 'provider-1',
          role: AppRole.independentProvider,
        ),
        _activeAdmin.copyWith(id: 'company-1', role: AppRole.company),
        _activeAdmin.copyWith(
          id: 'tech-1',
          role: AppRole.companyTechnician,
        ),
        _activeAdmin.copyWith(id: 'admin-suspended', status: 'suspended'),
        _activeAdmin.copyWith(
          id: 'admin-pending',
          status: 'pending_verification',
        ),
      ];

      for (final actor in unauthorizedActors) {
        await expectLater(
          service.createCategory(
            name: 'Unauthorized Category',
            description: 'Should never be stored.',
            actor: actor,
          ),
          throwsA(isA<UnauthorizedCategoryManagementException>()),
        );
      }

      final allDocs = await firestore.collection('categories').get();
      expect(allDocs.docs, isEmpty);
    });
  });
}
