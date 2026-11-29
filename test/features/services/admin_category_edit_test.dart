import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:service_pilot/core/constants/app_roles.dart';
import 'package:service_pilot/features/auth/models/user_model.dart';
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

UserModel _user(AppRole role, {String status = 'active'}) => UserModel(
      id: 'user-${role.name}-$status',
      fullName: 'Someone',
      email: '${role.name}@example.test',
      phoneNumber: '012000000',
      role: role,
      status: status,
    );

const _plumbingId = 'cat-plumbing';
const _newName = 'Plumbing, Pumps & Drains';
const _newDescription =
    'Leak repairs, water pump installs, bathroom fixtures and blocked drains.';

void main() {
  group('SCRUM-97 / ADM-5: edit a service category (Firestore)', () {
    late FakeFirebaseFirestore firestore;
    late FirestoreCategoryService service;
    late Map<String, dynamic> originalPlumbing;

    setUp(() async {
      firestore = FakeFirebaseFirestore();
      service = FirestoreCategoryService(firestore: firestore);
      await service.seedInitialCategories();
      await firestore.collection('categories').doc(_plumbingId).update({
        'createdAt': Timestamp.fromDate(DateTime.utc(2026, 11, 1)),
      });
      // Records that link to the category by its ID.
      await firestore.collection('providers').doc('prov-1').set({
        'id': 'prov-1',
        'name': 'Dara Plumbing',
        'categoryIds': [_plumbingId, 'cat-ac'],
      });
      await firestore.collection('offerings').doc('off-1').set({
        'id': 'off-1',
        'providerId': 'prov-1',
        'categoryId': _plumbingId,
        'title': 'Leak repair',
      });
      originalPlumbing =
          (await firestore.collection('categories').doc(_plumbingId).get())
              .data()!;
    });

    Future<Map<String, dynamic>> plumbingDoc() async =>
        (await firestore.collection('categories').doc(_plumbingId).get())
            .data()!;

    test('admin edit persists and keeps the ID, other fields and links',
        () async {
      final updated = await service.updateCategory(
        categoryId: _plumbingId,
        name: '  $_newName  ',
        description: '  $_newDescription ',
        actor: _activeAdmin,
      );

      expect(updated.id, _plumbingId);
      expect(updated.name, _newName);
      expect(updated.description, _newDescription);

      final stored = await plumbingDoc();
      expect(stored['id'], _plumbingId);
      expect(stored['name'], _newName);
      expect(stored['description'], _newDescription);
      expect(stored['updatedAt'], isA<Timestamp>());
      for (final kept in [
        'iconName',
        'providerCount',
        'isActive',
        'popularServices',
        'createdAt',
      ]) {
        expect(stored[kept], originalPlumbing[kept], reason: kept);
      }

      // No new document: the category was edited in place, not re-created.
      final all = await firestore.collection('categories').get();
      expect(all.docs, hasLength(CategoryService.defaultCategories.length));

      final provider =
          (await firestore.collection('providers').doc('prov-1').get()).data();
      expect(provider?['categoryIds'], [_plumbingId, 'cat-ac']);
      final offering =
          (await firestore.collection('offerings').doc('off-1').get()).data();
      expect(offering?['categoryId'], _plumbingId);

      // Customer discovery reads the new text.
      final discovered = await service.searchCategories('pumps');
      expect(discovered.map((c) => c.id), [_plumbingId]);
      expect((await service.getCategoryById(_plumbingId))?.name, _newName);
    });

    test('admin can change only the description and keep the same name',
        () async {
      await service.updateCategory(
        categoryId: _plumbingId,
        name: originalPlumbing['name'] as String,
        description: _newDescription,
        actor: _activeAdmin,
      );
      final stored = await plumbingDoc();
      expect(stored['name'], originalPlumbing['name']);
      expect(stored['description'], _newDescription);
    });

    test('non-admin, inactive admin and signed-out edits change nothing',
        () async {
      final actors = <UserModel?>[
        null,
        _user(AppRole.homeowner),
        _user(AppRole.independentProvider),
        _user(AppRole.company),
        _user(AppRole.companyTechnician),
        _activeAdmin.copyWith(status: 'suspended'),
      ];
      for (final actor in actors) {
        await expectLater(
          service.updateCategory(
            categoryId: _plumbingId,
            name: _newName,
            description: _newDescription,
            actor: actor,
          ),
          throwsA(isA<UnauthorizedCategoryManagementException>()),
          reason: '${actor?.role} ${actor?.status}',
        );
      }
      expect(await plumbingDoc(), originalPlumbing);
    });

    test('invalid edits change nothing', () async {
      final cases = <(String, String)>[
        ('', _newDescription),
        ('   ', _newDescription),
        ('A' * 101, _newDescription),
        (_newName, ''),
        (_newName, ' \n '),
        (_newName, 'B' * 501),
      ];
      for (final (name, description) in cases) {
        await expectLater(
          service.updateCategory(
            categoryId: _plumbingId,
            name: name,
            description: description,
            actor: _activeAdmin,
          ),
          throwsA(isA<InvalidCategoryException>()),
          reason: 'name=${name.length} description=${description.length}',
        );
      }
      expect(await plumbingDoc(), originalPlumbing);
    });

    test('a name used by another category is rejected, ignoring case',
        () async {
      await expectLater(
        service.updateCategory(
          categoryId: _plumbingId,
          name: '  electrical & WIRING ',
          description: _newDescription,
          actor: _activeAdmin,
        ),
        throwsA(isA<DuplicateCategoryException>()),
      );
      expect(await plumbingDoc(), originalPlumbing);
    });

    test('a missing category is reported and not created', () async {
      await expectLater(
        service.updateCategory(
          categoryId: 'cat-missing',
          name: _newName,
          description: _newDescription,
          actor: _activeAdmin,
        ),
        throwsA(isA<CategoryNotFoundException>()),
      );
      final missing =
          await firestore.collection('categories').doc('cat-missing').get();
      expect(missing.exists, isFalse);
    });
  });

  group('SCRUM-97 / ADM-5: edit a service category (in memory)', () {
    test('edits in place and enforces the same rules', () async {
      final service = CategoryService();
      final before = await service.getCategoryById(_plumbingId);

      final updated = await service.updateCategory(
        categoryId: _plumbingId,
        name: _newName,
        description: _newDescription,
        actor: _activeAdmin,
      );
      expect(updated.id, _plumbingId);
      expect(updated.iconName, before!.iconName);
      expect(updated.providerCount, before.providerCount);
      expect(updated.popularServices, before.popularServices);
      expect((await service.getCategories()).length,
          CategoryService.defaultCategories.length);

      await expectLater(
        service.updateCategory(
          categoryId: _plumbingId,
          name: 'Something else',
          description: _newDescription,
          actor: _user(AppRole.homeowner),
        ),
        throwsA(isA<UnauthorizedCategoryManagementException>()),
      );
      await expectLater(
        service.updateCategory(
          categoryId: _plumbingId,
          name: 'Appliance Repair',
          description: _newDescription,
          actor: _activeAdmin,
        ),
        throwsA(isA<DuplicateCategoryException>()),
      );
      await expectLater(
        service.updateCategory(
          categoryId: 'cat-missing',
          name: 'Roofing',
          description: _newDescription,
          actor: _activeAdmin,
        ),
        throwsA(isA<CategoryNotFoundException>()),
      );
      expect((await service.getCategoryById(_plumbingId))?.name, _newName);
    });
  });
}
