import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:service_pilot/features/auth/models/user_model.dart';
import 'package:service_pilot/features/services/models/category_model.dart';
import 'package:service_pilot/features/services/services/category_service.dart';

/// Production Cloud Firestore implementation of [ICategoryService].
///
/// Features:
/// - Fetches live service categories from Firestore `/categories`.
/// - Supports searching categories across titles, descriptions, and popular service tags.
/// - Supports authorized admin category creation (`ADM-4` / `SCRUM-96`).
/// - Resilient development fallback: seamlessly serves [_localCategories]
///   if the cloud database is empty or offline, preventing application crashes.
/// - Provides [seedInitialCategories] to batch-seed categories to Firestore.
class FirestoreCategoryService implements ICategoryService {
  final FirebaseFirestore? _injectedFirestore;
  final List<CategoryModel> _localCategories;

  FirestoreCategoryService({
    FirebaseFirestore? firestore,
    List<CategoryModel>? initialCategories,
  })  : _injectedFirestore = firestore,
        _localCategories = List<CategoryModel>.from(
          initialCategories ?? CategoryService.defaultCategories,
        );

  bool get _hasFirestore =>
      _injectedFirestore != null || Firebase.apps.isNotEmpty;

  FirebaseFirestore get _firestore =>
      _injectedFirestore ?? FirebaseFirestore.instance;

  static const String collectionName = 'categories';

  @override
  Future<List<CategoryModel>> getCategories() async {
    if (_hasFirestore) {
      try {
        final querySnapshot = await _firestore
            .collection(collectionName)
            .where('isActive', isEqualTo: true)
            .get();

        if (querySnapshot.docs.isNotEmpty) {
          return querySnapshot.docs
              .map((doc) => CategoryModel.fromFirestore(doc))
              .toList();
        }
      } catch (e) {
        debugPrint(
            '[FirestoreCategoryService] Firestore categories fetch error ($e); falling back to default categories.');
      }
    }

    // Resilient fallback to local/default Phnom Penh categories
    return List.unmodifiable(
      _localCategories.where((cat) => cat.isActive),
    );
  }

  @override
  Future<CategoryModel?> getCategoryById(String id) async {
    if (_hasFirestore) {
      try {
        final doc = await _firestore.collection(collectionName).doc(id).get();
        if (doc.exists) {
          return CategoryModel.fromFirestore(doc);
        }
      } catch (e) {
        debugPrint(
            '[FirestoreCategoryService] Get category by ID error ($e); checking default categories.');
      }
    }

    try {
      return _localCategories.firstWhere((cat) => cat.id == id && cat.isActive);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<List<CategoryModel>> searchCategories(String query) async {
    final cleanQuery = query.trim().toLowerCase();
    final allCategories = await getCategories();

    if (cleanQuery.isEmpty) {
      return allCategories;
    }

    return allCategories.where((cat) {
      final matchName = cat.name.toLowerCase().contains(cleanQuery);
      final matchDesc = cat.description.toLowerCase().contains(cleanQuery);
      final matchServices = cat.popularServices.any(
        (service) => service.toLowerCase().contains(cleanQuery),
      );
      return matchName || matchDesc || matchServices;
    }).toList();
  }

  @override
  Future<CategoryModel> createCategory({
    required String name,
    required String description,
    String iconName = CategoryValidation.defaultIconName,
    List<String> popularServices = const [],
    required UserModel? actor,
  }) async {
    final validated = CategoryValidation.validateCreateInput(
      name: name,
      description: description,
      iconName: iconName,
      popularServices: popularServices,
      actor: actor,
    );

    if (_hasFirestore) {
      final snapshot = await _firestore.collection(collectionName).get();
      final existingDocs =
          snapshot.docs.map((doc) => CategoryModel.fromFirestore(doc)).toList();

      if (CategoryValidation.hasDuplicateName(validated.name, existingDocs)) {
        throw DuplicateCategoryException(validated.name);
      }

      final id = CategoryValidation.buildUniqueCategoryId(
        validated.name,
        existingIds: existingDocs.map((c) => c.id),
      );
      final created = CategoryModel(
        id: id,
        name: validated.name,
        description: validated.description,
        iconName: validated.iconName,
        providerCount: 0,
        isActive: true,
        popularServices: validated.popularServices,
      );

      final docRef = _firestore.collection(collectionName).doc(id);
      await docRef.set({
        ...created.toMap(),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      _upsertLocalCategory(created);
      return created;
    }

    if (CategoryValidation.hasDuplicateName(validated.name, _localCategories)) {
      throw DuplicateCategoryException(validated.name);
    }

    final id = CategoryValidation.buildUniqueCategoryId(
      validated.name,
      existingIds: _localCategories.map((c) => c.id),
    );
    final created = CategoryModel(
      id: id,
      name: validated.name,
      description: validated.description,
      iconName: validated.iconName,
      providerCount: 0,
      isActive: true,
      popularServices: validated.popularServices,
    );
    _upsertLocalCategory(created);
    return created;
  }

  @override
  Future<CategoryModel> updateCategory({
    required String categoryId,
    required String name,
    required String description,
    required UserModel? actor,
  }) async {
    final validated = CategoryValidation.validateEditInput(
      name: name,
      description: description,
      actor: actor,
    );

    if (_hasFirestore) {
      final snapshot = await _firestore.collection(collectionName).get();
      final existingDocs =
          snapshot.docs.map((doc) => CategoryModel.fromFirestore(doc)).toList();
      final current =
          existingDocs.where((c) => c.id == categoryId).firstOrNull;
      if (current == null) throw CategoryNotFoundException(categoryId);

      if (CategoryValidation.hasDuplicateName(
        validated.name,
        existingDocs,
        excludingId: categoryId,
      )) {
        throw DuplicateCategoryException(validated.name);
      }

      // A partial update: the ID, icon, provider count, active flag, popular
      // services and createdAt stay exactly as stored.
      try {
        await _firestore.collection(collectionName).doc(categoryId).update({
          'name': validated.name,
          'description': validated.description,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      } on FirebaseException catch (e) {
        if (e.code == 'not-found') throw CategoryNotFoundException(categoryId);
        rethrow;
      }

      final updated = current.copyWith(
        name: validated.name,
        description: validated.description,
      );
      _upsertLocalCategory(updated);
      return updated;
    }

    final index = _localCategories.indexWhere((c) => c.id == categoryId);
    if (index == -1) throw CategoryNotFoundException(categoryId);
    if (CategoryValidation.hasDuplicateName(
      validated.name,
      _localCategories,
      excludingId: categoryId,
    )) {
      throw DuplicateCategoryException(validated.name);
    }
    final updated = _localCategories[index].copyWith(
      name: validated.name,
      description: validated.description,
    );
    _localCategories[index] = updated;
    return updated;
  }

  void _upsertLocalCategory(CategoryModel category) {
    final idx = _localCategories.indexWhere((c) => c.id == category.id);
    if (idx != -1) {
      _localCategories[idx] = category;
    } else {
      _localCategories.add(category);
    }
  }

  @override
  Future<void> seedInitialCategories() async {
    if (!_hasFirestore) return;

    try {
      final batch = _firestore.batch();
      for (final category in CategoryService.defaultCategories) {
        final docRef = _firestore.collection(collectionName).doc(category.id);
        batch.set(docRef, category.toMap(), SetOptions(merge: true));
      }
      await batch.commit();
      debugPrint(
          '[FirestoreCategoryService] Successfully seeded ${CategoryService.defaultCategories.length} categories to Firestore.');
    } catch (e) {
      debugPrint('[FirestoreCategoryService] Error seeding categories: $e');
    }
  }
}
