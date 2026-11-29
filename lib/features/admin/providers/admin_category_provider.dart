import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_pilot/features/services/models/category_model.dart';
import 'package:service_pilot/features/services/providers/category_provider.dart';

/// Active categories a Platform Admin can choose to edit (`ADM-5` / `SCRUM-97`).
///
/// Separate from the homeowner search list so an admin's edit list is never
/// filtered by a customer's search query.
final adminCategoriesProvider =
    FutureProvider.autoDispose<List<CategoryModel>>((ref) async {
  final categories = await ref.watch(categoryServiceProvider).getCategories();
  return [...categories]
    ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
});

/// A fresh read of one category for the edit form (`ADM-5` / `SCRUM-97`).
///
/// Auto-disposed so reopening the form always shows the stored values rather
/// than a cached copy.
final adminEditableCategoryProvider =
    FutureProvider.autoDispose.family<CategoryModel?, String>((ref, id) {
  return ref.watch(categoryServiceProvider).getCategoryById(id);
});
