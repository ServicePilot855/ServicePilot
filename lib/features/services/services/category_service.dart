import 'package:service_pilot/core/constants/app_roles.dart';
import 'package:service_pilot/features/auth/models/user_model.dart';
import 'package:service_pilot/features/services/models/category_model.dart';

/// Validation failure kind for category form fields.
enum CategoryInputError {
  required,
  tooLong,
}

/// Thrown when a non-admin or inactive account attempts catalog administration.
class UnauthorizedCategoryManagementException implements Exception {
  final String? userId;
  final String? role;

  const UnauthorizedCategoryManagementException({this.userId, this.role});

  @override
  String toString() =>
      'UnauthorizedCategoryManagementException(userId: $userId, role: $role)';
}

/// Thrown when category input fails required or length rules.
class InvalidCategoryException implements Exception {
  final String message;

  const InvalidCategoryException(this.message);

  @override
  String toString() => 'InvalidCategoryException($message)';
}

/// Thrown when a category with the same name already exists in the catalog.
class DuplicateCategoryException implements Exception {
  final String categoryName;

  const DuplicateCategoryException(this.categoryName);

  @override
  String toString() => 'DuplicateCategoryException($categoryName)';
}

/// Thrown when the category being edited no longer exists in the catalog.
class CategoryNotFoundException implements Exception {
  final String categoryId;

  const CategoryNotFoundException(this.categoryId);

  @override
  String toString() => 'CategoryNotFoundException($categoryId)';
}

/// Shared validation and ID generation rules for service categories
/// (`ADM-4` create, `ADM-5` edit).
///
/// Mirrors `/categories/{categoryId}` constraints in `firestore.rules`.
class CategoryValidation {
  CategoryValidation._();

  static const int maxIdLength = 50;
  static const int maxNameLength = 100;
  static const int maxDescriptionLength = 500;
  static const int maxIconNameLength = 50;
  static const int maxPopularServices = 20;
  static const String defaultIconName = 'tools';

  static const List<String> selectableIcons = [
    'tools',
    'ac_unit',
    'plumbing',
    'bolt',
    'appliance',
    'cleaning',
    'build',
  ];

  static CategoryInputError? checkName(String? raw) {
    final trimmed = raw?.trim() ?? '';
    if (trimmed.isEmpty) return CategoryInputError.required;
    if (trimmed.length > maxNameLength) return CategoryInputError.tooLong;
    return null;
  }

  static CategoryInputError? checkDescription(String? raw) {
    final trimmed = raw?.trim() ?? '';
    if (trimmed.isEmpty) return CategoryInputError.required;
    if (trimmed.length > maxDescriptionLength) return CategoryInputError.tooLong;
    return null;
  }

  static ({
    String name,
    String description,
    String iconName,
    List<String> popularServices,
  }) validateCreateInput({
    required String name,
    required String description,
    required String iconName,
    required List<String> popularServices,
    required UserModel? actor,
  }) {
    final details = validateEditInput(
      name: name,
      description: description,
      actor: actor,
    );

    final cleanIcon = iconName.trim();
    if (cleanIcon.isEmpty ||
        cleanIcon.length > maxIconNameLength ||
        cleanIcon.contains('/')) {
      throw const InvalidCategoryException('Invalid category icon.');
    }

    final cleanPopular = popularServices
        .map((service) => service.trim())
        .where((service) => service.isNotEmpty)
        .toList(growable: false);
    if (cleanPopular.length > maxPopularServices) {
      throw const InvalidCategoryException(
        'Too many popular service tags.',
      );
    }

    return (
      name: details.name,
      description: details.description,
      iconName: cleanIcon,
      popularServices: cleanPopular,
    );
  }

  /// Checks the actor and the editable fields of a category (`ADM-5`).
  ///
  /// Returns the trimmed name and description. Throws
  /// [UnauthorizedCategoryManagementException] for anyone other than an
  /// active Platform Admin and [InvalidCategoryException] for invalid text.
  static ({String name, String description}) validateEditInput({
    required String name,
    required String description,
    required UserModel? actor,
  }) {
    if (actor == null || !actor.isAdmin || !actor.isActive) {
      throw UnauthorizedCategoryManagementException(
        userId: actor?.id,
        role: actor?.role.value,
      );
    }

    final nameError = checkName(name);
    if (nameError == CategoryInputError.required) {
      throw const InvalidCategoryException('Category name is required.');
    }
    if (nameError == CategoryInputError.tooLong) {
      throw const InvalidCategoryException(
        'Category name exceeds $maxNameLength characters.',
      );
    }

    final descriptionError = checkDescription(description);
    if (descriptionError == CategoryInputError.required) {
      throw const InvalidCategoryException('Category description is required.');
    }
    if (descriptionError == CategoryInputError.tooLong) {
      throw const InvalidCategoryException(
        'Category description exceeds $maxDescriptionLength characters.',
      );
    }

    return (name: name.trim(), description: description.trim());
  }

  /// Whether another category already uses [trimmedName], ignoring case.
  ///
  /// Pass [excludingId] when editing so the category's own name doesn't count.
  static bool hasDuplicateName(
    String trimmedName,
    Iterable<CategoryModel> existing, {
    String? excludingId,
  }) {
    final target = trimmedName.trim().toLowerCase();
    return existing.any(
      (c) => c.id != excludingId && c.name.trim().toLowerCase() == target,
    );
  }

  static String buildUniqueCategoryId(
    String trimmedName, {
    required Iterable<String> existingIds,
    String? fallbackToken,
  }) {
    final asciiSlug = trimmedName
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');

    final rawBase = asciiSlug.isNotEmpty
        ? 'cat-$asciiSlug'
        : 'cat-${fallbackToken ?? DateTime.now().microsecondsSinceEpoch}';

    const maxBaseLen = maxIdLength - 6; // Room for collision suffix like '-9999'
    var base = rawBase.length > maxBaseLen
        ? rawBase.substring(0, maxBaseLen).replaceAll(RegExp(r'-+$'), '')
        : rawBase;
    if (base.isEmpty || base == 'cat') {
      base = 'cat-${fallbackToken ?? DateTime.now().microsecondsSinceEpoch}';
      if (base.length > maxBaseLen) base = base.substring(0, maxBaseLen);
    }

    final used = existingIds.toSet();
    if (!used.contains(base)) return base;

    var suffix = 2;
    while (true) {
      final tag = '-$suffix';
      final prefixLimit = maxIdLength - tag.length;
      final prefix = base.length > prefixLimit
          ? base.substring(0, prefixLimit).replaceAll(RegExp(r'-+$'), '')
          : base;
      final candidate = '$prefix$tag';
      if (!used.contains(candidate)) return candidate;
      suffix++;
    }
  }
}

/// Contract for category retrieval, search, and catalog creation operations.
///
/// Corresponds to US-09 (SCRUM-41) and ADM-4 (SCRUM-96).
abstract class ICategoryService {
  /// Fetches all active service categories.
  Future<List<CategoryModel>> getCategories();

  /// Fetches a single category by its unique ID.
  Future<CategoryModel?> getCategoryById(String id);

  /// Searches categories by query term (matches name or description).
  Future<List<CategoryModel>> searchCategories(String query);

  /// Creates and activates a new service category in the catalog (`ADM-4` / `SCRUM-96`).
  Future<CategoryModel> createCategory({
    required String name,
    required String description,
    String iconName = CategoryValidation.defaultIconName,
    List<String> popularServices = const [],
    required UserModel? actor,
  });

  /// Corrects an existing category's name and description (`ADM-5` / `SCRUM-97`).
  ///
  /// Only those two fields change. The category keeps its ID, so providers
  /// and offerings linked to it stay linked; its icon, provider count, active
  /// flag and popular services are left as they are. Throws
  /// [UnauthorizedCategoryManagementException], [InvalidCategoryException],
  /// [DuplicateCategoryException] or [CategoryNotFoundException] without
  /// changing the record.
  Future<CategoryModel> updateCategory({
    required String categoryId,
    required String name,
    required String description,
    required UserModel? actor,
  });

  /// Seeds initial service categories into database if empty.
  Future<void> seedInitialCategories();
}

/// Production and testable implementation of [ICategoryService].
class CategoryService implements ICategoryService {
  final List<CategoryModel> _categories;

  CategoryService({List<CategoryModel>? initialCategories})
      : _categories =
            List<CategoryModel>.from(initialCategories ?? defaultCategories);

  /// Default categories tailored for Phnom Penh home services per ServicePilot specifications.
  static final List<CategoryModel> defaultCategories = [
    const CategoryModel(
      id: 'cat-ac',
      name: 'Air Conditioner Repair & Care',
      description:
          'Deep chemical wash, refrigerant gas refill, compressor inspection, and leak fixes.',
      iconName: 'ac_unit',
      providerCount: 12,
      popularServices: ['Deep Cleaning', 'Gas Top-up', 'Water Leak Fix', 'Installation'],
    ),
    const CategoryModel(
      id: 'cat-plumbing',
      name: 'Plumbing & Drainage',
      description:
          'Pipe leak repairs, bathroom fixtures, pump installation, and drain unblocking.',
      iconName: 'plumbing',
      providerCount: 9,
      popularServices: ['Leak Detection', 'Pipe Replacement', 'Toilet Repair', 'Water Heater'],
    ),
    const CategoryModel(
      id: 'cat-electrical',
      name: 'Electrical & Wiring',
      description:
          'Short circuit diagnosis, breaker replacement, smart switch setup, and fixture installation.',
      iconName: 'bolt',
      providerCount: 8,
      popularServices: ['Short Circuit Fix', 'Ceiling Fan Install', 'Lighting', 'Breaker Box'],
    ),
    const CategoryModel(
      id: 'cat-appliance',
      name: 'Appliance Repair',
      description:
          'Diagnostics and repair for refrigerators, washing machines, microwaves, and ovens.',
      iconName: 'appliance',
      providerCount: 7,
      popularServices: ['Washing Machine', 'Refrigerator', 'Microwave', 'Induction Cooker'],
    ),
    const CategoryModel(
      id: 'cat-cleaning',
      name: 'Home & Room Cleaning',
      description:
          'Comprehensive deep cleaning, move-in/move-out sanitize, and upholstery vacuuming.',
      iconName: 'cleaning',
      providerCount: 15,
      popularServices: ['Deep Clean', 'Sofa Washing', 'Move-in Sanitization', 'Post-renovation'],
    ),
    const CategoryModel(
      id: 'cat-locksmith',
      name: 'Locksmith & Security',
      description:
          'Door lock replacement, emergency lockout assistance, and digital lock setup.',
      iconName: 'tools',
      providerCount: 0, // Demonstrates empty-state requirement in US-09 AC
      popularServices: ['Emergency Lockout', 'Key Duplication', 'Smart Lock'],
    ),
  ];

  @override
  Future<List<CategoryModel>> getCategories() async {
    // Return all active categories
    return List.unmodifiable(
      _categories.where((cat) => cat.isActive),
    );
  }

  @override
  Future<CategoryModel?> getCategoryById(String id) async {
    try {
      return _categories.firstWhere((cat) => cat.id == id && cat.isActive);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<List<CategoryModel>> searchCategories(String query) async {
    final cleanQuery = query.trim().toLowerCase();
    if (cleanQuery.isEmpty) {
      return getCategories();
    }

    return _categories.where((cat) {
      if (!cat.isActive) return false;
      final matchName = cat.name.toLowerCase().contains(cleanQuery);
      final matchDesc = cat.description.toLowerCase().contains(cleanQuery);
      final matchServices = cat.popularServices.any(
        (s) => s.toLowerCase().contains(cleanQuery),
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

    if (CategoryValidation.hasDuplicateName(validated.name, _categories)) {
      throw DuplicateCategoryException(validated.name);
    }

    final id = CategoryValidation.buildUniqueCategoryId(
      validated.name,
      existingIds: _categories.map((cat) => cat.id),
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
    _categories.add(created);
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

    final index = _categories.indexWhere((cat) => cat.id == categoryId);
    if (index == -1) throw CategoryNotFoundException(categoryId);

    if (CategoryValidation.hasDuplicateName(
      validated.name,
      _categories,
      excludingId: categoryId,
    )) {
      throw DuplicateCategoryException(validated.name);
    }

    final updated = _categories[index].copyWith(
      name: validated.name,
      description: validated.description,
    );
    _categories[index] = updated;
    return updated;
  }

  @override
  Future<void> seedInitialCategories() async {
    // In-memory implementation is a no-op since defaultCategories are already loaded.
  }
}
