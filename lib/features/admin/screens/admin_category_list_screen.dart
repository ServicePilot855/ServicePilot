import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_pilot/core/theme/app_theme.dart';
import 'package:service_pilot/features/admin/providers/admin_category_provider.dart';
import 'package:service_pilot/features/admin/providers/admin_provider_approval_provider.dart';
import 'package:service_pilot/features/admin/screens/admin_edit_category_screen.dart';
import 'package:service_pilot/features/services/models/category_model.dart';
import 'package:service_pilot/l10n/l10n.dart';
import 'package:service_pilot/shared/widgets/sp_button.dart';
import 'package:service_pilot/shared/widgets/sp_layout.dart';

/// Lists active categories so a Platform Admin can pick one to edit
/// (`ADM-5` / `SCRUM-97`).
class AdminCategoryListScreen extends ConsumerWidget {
  const AdminCategoryListScreen({super.key});

  static const path = '/admin/categories';

  static void back(BuildContext context) {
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
        title: l10n.adminEditCategoriesTitle,
        onBack: () => back(context),
        children: [
          SpStatusHero(
            key: const Key('admin_edit_categories_access_denied'),
            icon: Icons.lock_outline_rounded,
            title: l10n.adminAccessDeniedTitle,
            message: l10n.adminEditCategoryDenied,
            tone: SpTone.danger,
          ),
        ],
      );
    }

    return SpFlowPage(
      title: l10n.adminEditCategoriesTitle,
      onBack: () => back(context),
      children: [
        SpPageHeader(
          title: l10n.adminEditCategoriesTitle,
          subtitle: l10n.adminEditCategoriesSubtitle,
        ),
        const SizedBox(height: 24),
        ref.watch(adminCategoriesProvider).when(
              data: (categories) {
                if (categories.isEmpty) {
                  return SpNotice(
                    key: const Key('admin_edit_categories_empty'),
                    icon: Icons.category_outlined,
                    message: l10n.adminEditCategoriesEmpty,
                    tone: SpTone.neutral,
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < categories.length; i++) ...[
                      if (i > 0)
                        const Divider(height: 1, color: AppTheme.border),
                      _CategoryRow(category: categories[i]),
                    ],
                  ],
                );
              },
              loading: () => Center(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: CircularProgressIndicator(
                    color: AppTheme.primary,
                    semanticsLabel: l10n.adminEditCategoriesLoading,
                  ),
                ),
              ),
              error: (error, _) {
                debugPrint('[AdminCategoryList] load error: $error');
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SpNotice(
                      key: const Key('admin_edit_categories_error'),
                      icon: Icons.error_outline_rounded,
                      message: l10n.adminEditCategoriesLoadError,
                      tone: SpTone.danger,
                    ),
                    const SizedBox(height: 12),
                    SpSecondaryButton(
                      label: l10n.bookingInboxRetry,
                      wrapLabel: true,
                      onPressed: () => ref.invalidate(adminCategoriesProvider),
                    ),
                  ],
                );
              },
            ),
      ],
    );
  }
}

/// One flat, full-width row: name and description, with an edit affordance.
class _CategoryRow extends StatelessWidget {
  const _CategoryRow({required this.category});

  final CategoryModel category;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: context.l10n.adminEditCategoryAction(category.name),
      excludeSemantics: true,
      child: InkWell(
        key: Key('admin_edit_category_row_${category.id}'),
        onTap: () =>
            context.push(AdminEditCategoryScreen.pathFor(category.id)),
        focusColor: AppTheme.primarySoft,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Row(
              children: [
                Icon(category.iconData, size: 24, color: AppTheme.textSecondary),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        category.name,
                        style: AppTheme.text(
                          size: 16.5,
                          weight: FontWeight.w600,
                          color: AppTheme.textPrimary,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        category.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.text(
                          size: 14,
                          color: AppTheme.textSecondary,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.edit_outlined, color: AppTheme.primary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
