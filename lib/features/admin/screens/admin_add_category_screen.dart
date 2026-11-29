import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_pilot/core/theme/app_theme.dart';
import 'package:service_pilot/features/admin/providers/admin_provider_approval_provider.dart';
import 'package:service_pilot/features/auth/models/user_model.dart';
import 'package:service_pilot/features/services/models/category_model.dart';
import 'package:service_pilot/features/services/providers/category_provider.dart';
import 'package:service_pilot/features/services/services/category_service.dart';
import 'package:service_pilot/l10n/l10n.dart';
import 'package:service_pilot/shared/widgets/sp_button.dart';
import 'package:service_pilot/shared/widgets/sp_layout.dart';
import 'package:service_pilot/shared/widgets/sp_text_field.dart';

/// Platform Admin screen to add a new active service category (`ADM-4` / `SCRUM-96`).
class AdminAddCategoryScreen extends ConsumerWidget {
  const AdminAddCategoryScreen({super.key});

  static const path = '/admin/categories/new';

  static void _back(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/home/admin');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final actor = ref.watch(activeAdminActorProvider);

    if (actor == null || !actor.isAdmin || !actor.isActive) {
      return SpFlowPage(
        title: l10n.adminAddCategoryTitle,
        onBack: () => _back(context),
        children: [
          SpStatusHero(
            key: const Key('admin_add_category_access_denied'),
            icon: Icons.lock_outline_rounded,
            title: l10n.adminAccessDeniedTitle,
            message: l10n.adminAddCategoryDenied,
            tone: SpTone.danger,
          ),
        ],
      );
    }

    return _AddCategoryForm(key: ValueKey(actor.id), actor: actor);
  }
}

class _AddCategoryForm extends ConsumerStatefulWidget {
  const _AddCategoryForm({super.key, required this.actor});

  final UserModel actor;

  @override
  ConsumerState<_AddCategoryForm> createState() => _AddCategoryFormState();
}

class _AddCategoryFormState extends ConsumerState<_AddCategoryForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _selectedIcon = CategoryValidation.defaultIconName;
  bool _isSubmitting = false;
  String? _submitError;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  String _iconLabel(BuildContext context, String iconName) {
    final l10n = context.l10n;
    return switch (iconName) {
      'ac_unit' => l10n.adminCategoryIconAc,
      'plumbing' => l10n.adminCategoryIconPlumbing,
      'bolt' => l10n.adminCategoryIconElectrical,
      'appliance' => l10n.adminCategoryIconAppliance,
      'cleaning' => l10n.adminCategoryIconCleaning,
      'build' => l10n.adminCategoryIconGeneral,
      _ => l10n.adminCategoryIconTools,
    };
  }

  IconData _iconDataFor(String iconName) {
    return CategoryModel(
      id: '',
      name: '',
      description: '',
      iconName: iconName,
    ).iconData;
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
      final created = await ref.read(categoryServiceProvider).createCategory(
            name: _nameController.text,
            description: _descriptionController.text,
            iconName: _selectedIcon,
            actor: widget.actor,
          );
      ref.invalidate(categoriesListProvider);
      ref.invalidate(categoryByIdProvider(created.id));

      if (!mounted) return;
      setState(() => _isSubmitting = false);
      await showSpResultSheet(
        context,
        icon: Icons.check_circle_outline_rounded,
        tone: SpTone.success,
        title: l10n.adminAddCategorySuccessTitle,
        message: l10n.adminAddCategorySuccessMessage(created.name),
        actionLabel: l10n.adminAddCategoryDone,
        actionKey: const Key('admin_add_category_done_button'),
      );
      if (mounted) {
        AdminAddCategoryScreen._back(context);
      }
    } on UnauthorizedCategoryManagementException {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
          _submitError = l10n.adminAddCategoryDenied;
        });
      }
    } on DuplicateCategoryException {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
          _submitError = l10n.adminAddCategoryDuplicate;
        });
      }
    } on InvalidCategoryException {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
          _submitError = l10n.adminCategoryNameRequired;
        });
      }
    } on FirebaseException catch (e) {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
          _submitError = e.code == 'permission-denied'
              ? l10n.adminAddCategoryDenied
              : l10n.adminAddCategoryError;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
          _submitError = l10n.adminAddCategoryError;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Form(
      key: _formKey,
      child: SpFlowPage(
        title: l10n.adminAddCategoryTitle,
        onBack: () => AdminAddCategoryScreen._back(context),
        bottom: SpPrimaryButton(
          key: const Key('admin_add_category_submit_button'),
          label: l10n.adminAddCategorySubmit,
          onPressed: _isSubmitting ? null : _submit,
          isLoading: _isSubmitting,
          wrapLabel: true,
        ),
        children: [
          SpPageHeader(
            title: l10n.adminAddCategoryTitle,
            subtitle: l10n.adminAddCategorySubtitle,
          ),
          if (_submitError != null) ...[
            const SizedBox(height: 16),
            Semantics(
              liveRegion: true,
              child: SpNotice(
                key: const Key('admin_add_category_error_notice'),
                icon: Icons.error_outline_rounded,
                message: _submitError!,
                tone: SpTone.danger,
              ),
            ),
          ],
          const SizedBox(height: 24),
          SpTextField(
            key: const Key('admin_category_name_field'),
            label: l10n.adminCategoryNameLabel,
            hint: l10n.adminCategoryNameHint,
            controller: _nameController,
            prefixIcon: Icons.category_outlined,
            maxLength: CategoryValidation.maxNameLength,
            textInputAction: TextInputAction.next,
            readOnly: _isSubmitting,
            onChanged: (_) {
              if (_submitError != null) setState(() => _submitError = null);
            },
            validator: (value) => switch (CategoryValidation.checkName(value)) {
              CategoryInputError.required => l10n.adminCategoryNameRequired,
              CategoryInputError.tooLong => l10n.adminCategoryNameTooLong,
              null => null,
            },
          ),
          const SizedBox(height: 16),
          SpTextField(
            key: const Key('admin_category_description_field'),
            label: l10n.adminCategoryDescriptionLabel,
            hint: l10n.adminCategoryDescriptionHint,
            controller: _descriptionController,
            prefixIcon: Icons.description_outlined,
            maxLines: 3,
            maxLength: CategoryValidation.maxDescriptionLength,
            keyboardType: TextInputType.multiline,
            readOnly: _isSubmitting,
            onChanged: (_) {
              if (_submitError != null) setState(() => _submitError = null);
            },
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
          Text(
            l10n.adminCategoryIconLabel,
            style: AppTheme.text(
              size: 14,
              weight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final iconName in CategoryValidation.selectableIcons)
                ChoiceChip(
                  key: Key('admin_category_icon_$iconName'),
                  label: Text(
                    _iconLabel(context, iconName),
                    style: AppTheme.text(
                      size: 13.5,
                      weight: FontWeight.w600,
                      color: _selectedIcon == iconName
                          ? AppTheme.primary
                          : AppTheme.textPrimary,
                    ),
                  ),
                  avatar: Icon(
                    _iconDataFor(iconName),
                    size: 18,
                    color: _selectedIcon == iconName
                        ? AppTheme.primary
                        : AppTheme.textSecondary,
                  ),
                  selected: _selectedIcon == iconName,
                  selectedColor: AppTheme.primarySoft,
                  backgroundColor: AppTheme.surface,
                  side: BorderSide(
                    color: _selectedIcon == iconName
                        ? AppTheme.primary
                        : AppTheme.fieldBorder,
                    width: _selectedIcon == iconName ? 2 : 1,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusChip),
                  ),
                  materialTapTargetSize: MaterialTapTargetSize.padded,
                  onSelected: _isSubmitting
                      ? null
                      : (selected) {
                          if (selected) {
                            setState(() => _selectedIcon = iconName);
                          }
                        },
                ),
            ],
          ),
        ],
      ),
    );
  }
}
