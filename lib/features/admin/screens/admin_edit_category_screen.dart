import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_pilot/core/theme/app_theme.dart';
import 'package:service_pilot/features/admin/providers/admin_category_provider.dart';
import 'package:service_pilot/features/admin/providers/admin_provider_approval_provider.dart';
import 'package:service_pilot/features/auth/models/user_model.dart';
import 'package:service_pilot/features/services/models/category_model.dart';
import 'package:service_pilot/features/services/providers/category_provider.dart';
import 'package:service_pilot/features/services/services/category_service.dart';
import 'package:service_pilot/l10n/l10n.dart';
import 'package:service_pilot/shared/widgets/sp_button.dart';
import 'package:service_pilot/shared/widgets/sp_layout.dart';
import 'package:service_pilot/shared/widgets/sp_text_field.dart';

/// Platform Admin form to correct a category's name and description
/// (`ADM-5` / `SCRUM-97`).
///
/// The category keeps its ID, so provider and offering links survive the edit.
class AdminEditCategoryScreen extends ConsumerWidget {
  const AdminEditCategoryScreen({super.key, required this.categoryId});

  final String categoryId;

  static const routePath = '/admin/categories/:categoryId/edit';

  static String pathFor(String categoryId) =>
      '/admin/categories/${Uri.encodeComponent(categoryId)}/edit';

  static void back(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/admin/categories');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final actor = ref.watch(activeAdminActorProvider);

    if (actor == null || !actor.isAdmin || !actor.isActive) {
      return SpFlowPage(
        title: l10n.adminEditCategoryTitle,
        onBack: () => back(context),
        children: [
          SpStatusHero(
            key: const Key('admin_edit_category_access_denied'),
            icon: Icons.lock_outline_rounded,
            title: l10n.adminAccessDeniedTitle,
            message: l10n.adminEditCategoryDenied,
            tone: SpTone.danger,
          ),
        ],
      );
    }

    return ref.watch(adminEditableCategoryProvider(categoryId)).when(
          data: (category) {
            if (category == null) {
              return SpFlowPage(
                title: l10n.adminEditCategoryTitle,
                onBack: () => back(context),
                children: [
                  SpStatusHero(
                    key: const Key('admin_edit_category_not_found'),
                    icon: Icons.search_off_rounded,
                    title: l10n.adminEditCategoryNotFoundTitle,
                    message: l10n.adminEditCategoryNotFound,
                    tone: SpTone.neutral,
                  ),
                ],
              );
            }
            return _EditCategoryForm(
              key: ValueKey('${actor.id}/${category.id}'),
              actor: actor,
              category: category,
            );
          },
          loading: () => SpFlowPage(
            title: l10n.adminEditCategoryTitle,
            onBack: () => back(context),
            children: [
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: CircularProgressIndicator(
                    color: AppTheme.primary,
                    semanticsLabel: l10n.adminEditCategoriesLoading,
                  ),
                ),
              ),
            ],
          ),
          error: (error, _) {
            debugPrint('[AdminEditCategory] load error: $error');
            return SpFlowPage(
              title: l10n.adminEditCategoryTitle,
              onBack: () => back(context),
              children: [
                SpNotice(
                  key: const Key('admin_edit_category_load_error'),
                  icon: Icons.error_outline_rounded,
                  message: l10n.adminEditCategoryLoadError,
                  tone: SpTone.danger,
                ),
                const SizedBox(height: 12),
                SpSecondaryButton(
                  label: l10n.bookingInboxRetry,
                  wrapLabel: true,
                  onPressed: () =>
                      ref.invalidate(adminEditableCategoryProvider(categoryId)),
                ),
              ],
            );
          },
        );
  }
}

class _EditCategoryForm extends ConsumerStatefulWidget {
  const _EditCategoryForm({
    super.key,
    required this.actor,
    required this.category,
  });

  final UserModel actor;
  final CategoryModel category;

  @override
  ConsumerState<_EditCategoryForm> createState() => _EditCategoryFormState();
}

class _EditCategoryFormState extends ConsumerState<_EditCategoryForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  bool _isSubmitting = false;
  String? _submitError;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.category.name);
    _descriptionController =
        TextEditingController(text: widget.category.description);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  /// Save stays disabled until the trimmed text differs from what is stored.
  bool get _hasChanges =>
      _nameController.text.trim() != widget.category.name.trim() ||
      _descriptionController.text.trim() !=
          widget.category.description.trim();

  void _onEdited(String _) {
    setState(() => _submitError = null);
  }

  Future<void> _submit() async {
    if (_isSubmitting || !_formKey.currentState!.validate()) {
      return;
    }

    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _isSubmitting = true;
      _submitError = null;
    });

    final l10n = context.l10n;
    try {
      final updated = await ref.read(categoryServiceProvider).updateCategory(
            categoryId: widget.category.id,
            name: _nameController.text,
            description: _descriptionController.text,
            actor: widget.actor,
          );
      // Customer discovery and the admin list read the new text next time.
      ref.invalidate(categoriesListProvider);
      ref.invalidate(categoryByIdProvider(updated.id));
      ref.invalidate(adminCategoriesProvider);

      if (!mounted) return;
      setState(() => _isSubmitting = false);
      await showSpResultSheet(
        context,
        icon: Icons.check_circle_outline_rounded,
        tone: SpTone.success,
        title: l10n.adminEditCategorySuccessTitle,
        message: l10n.adminEditCategorySuccessMessage(updated.name),
        actionLabel: l10n.adminEditCategoryDone,
        actionKey: const Key('admin_edit_category_done_button'),
      );
      if (mounted) AdminEditCategoryScreen.back(context);
    } on UnauthorizedCategoryManagementException {
      _fail(l10n.adminEditCategoryDenied);
    } on DuplicateCategoryException {
      _fail(l10n.adminAddCategoryDuplicate);
    } on CategoryNotFoundException {
      _fail(l10n.adminEditCategoryNotFound);
    } on InvalidCategoryException {
      // Field validators catch these first; this is a backstop.
      _formKey.currentState?.validate();
      _fail(l10n.adminEditCategoryError);
    } on FirebaseException catch (e) {
      _fail(
        e.code == 'permission-denied'
            ? l10n.adminEditCategoryDenied
            : l10n.adminEditCategoryError,
      );
    } catch (e) {
      debugPrint('[AdminEditCategory] save error: $e');
      _fail(l10n.adminEditCategoryError);
    }
  }

  void _fail(String message) {
    if (!mounted) return;
    setState(() {
      _isSubmitting = false;
      _submitError = message;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Form(
      key: _formKey,
      child: SpFlowPage(
        title: l10n.adminEditCategoryTitle,
        onBack: () => AdminEditCategoryScreen.back(context),
        bottom: SpPrimaryButton(
          key: const Key('admin_edit_category_submit_button'),
          label: l10n.adminEditCategorySubmit,
          onPressed: _isSubmitting || !_hasChanges ? null : _submit,
          isLoading: _isSubmitting,
          wrapLabel: true,
        ),
        children: [
          SpPageHeader(
            title: l10n.adminEditCategoryTitle,
            subtitle: l10n.adminEditCategorySubtitle,
          ),
          if (_submitError != null) ...[
            const SizedBox(height: 16),
            Semantics(
              liveRegion: true,
              child: SpNotice(
                key: const Key('admin_edit_category_error_notice'),
                icon: Icons.error_outline_rounded,
                message: _submitError!,
                tone: SpTone.danger,
              ),
            ),
          ],
          const SizedBox(height: 24),
          SpTextField(
            key: const Key('admin_edit_category_name_field'),
            label: l10n.adminCategoryNameLabel,
            hint: l10n.adminCategoryNameHint,
            controller: _nameController,
            prefixIcon: Icons.category_outlined,
            maxLength: CategoryValidation.maxNameLength,
            textInputAction: TextInputAction.next,
            readOnly: _isSubmitting,
            onChanged: _onEdited,
            validator: (value) => switch (CategoryValidation.checkName(value)) {
              CategoryInputError.required => l10n.adminCategoryNameRequired,
              CategoryInputError.tooLong => l10n.adminCategoryNameTooLong,
              null => null,
            },
          ),
          const SizedBox(height: 16),
          SpTextField(
            key: const Key('admin_edit_category_description_field'),
            label: l10n.adminCategoryDescriptionLabel,
            hint: l10n.adminCategoryDescriptionHint,
            controller: _descriptionController,
            prefixIcon: Icons.description_outlined,
            maxLines: 3,
            maxLength: CategoryValidation.maxDescriptionLength,
            keyboardType: TextInputType.multiline,
            readOnly: _isSubmitting,
            onChanged: _onEdited,
            validator: (value) =>
                switch (CategoryValidation.checkDescription(value)) {
              CategoryInputError.required =>
                l10n.adminCategoryDescriptionRequired,
              CategoryInputError.tooLong =>
                l10n.adminCategoryDescriptionTooLong,
              null => null,
            },
          ),
          const SizedBox(height: 16),
          SpNotice(
            key: const Key('admin_edit_category_links_notice'),
            icon: Icons.link_rounded,
            message: l10n.adminEditCategoryKeepsLinks,
            tone: SpTone.neutral,
          ),
        ],
      ),
    );
  }
}
