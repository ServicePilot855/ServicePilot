import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_pilot/core/auth/auth_provider.dart';
import 'package:service_pilot/core/constants/app_roles.dart';
import 'package:service_pilot/core/theme/app_theme.dart';
import 'package:service_pilot/l10n/l10n.dart';
import 'package:service_pilot/shared/widgets/sp_brand.dart';
import 'package:service_pilot/shared/widgets/sp_tabs.dart';

/// Top of a role's first tab: the brand mark, the role, and a greeting.
class HomeGreetingHeader extends ConsumerWidget {
  const HomeGreetingHeader({
    super.key,
    required this.role,
    this.displayName,
    this.companyName,
  });

  final AppRole role;

  /// Overrides the account name (for example a provider's listed name).
  final String? displayName;
  final String? companyName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final user = ref.watch(currentUserProvider);
    final custom = displayName?.trim() ?? '';
    final name =
        custom.isNotEmpty ? custom : (user?.fullName ?? l10n.homeFallbackName);
    final firstName = name.trim().split(RegExp(r'\s+')).first;
    final company = role == AppRole.company ? companyName : user?.companyName;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const SpLogoMark(size: 34),
            const SizedBox(width: 12),
            Expanded(
              child: Align(
                alignment: Alignment.centerRight,
                child: _RoleChip(label: role.label(l10n)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Semantics(
          header: true,
          child: Text(
            l10n.homeGreeting(firstName),
            style: AppTheme.display(size: 26, height: 1.5),
          ),
        ),
        Text(
          company == null ? name : l10n.homeNameWithCompany(name, company),
          style: AppTheme.text(
            size: 15,
            color: AppTheme.textSecondary,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}

class _RoleChip extends StatelessWidget {
  const _RoleChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppTheme.surfaceElevated,
        borderRadius: BorderRadius.circular(AppTheme.radiusChip),
      ),
      child: Text(
        label,
        style: AppTheme.text(
          size: 13,
          weight: FontWeight.w600,
          color: AppTheme.textSecondary,
          height: 1.4,
        ),
      ),
    );
  }
}

/// One row in the Account tab's action list.
class AccountAction {
  const AccountAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Key? key;
}

/// The Account tab every role shares: who is signed in, account actions for
/// that role, and Log out.
class AccountTab extends ConsumerWidget {
  const AccountTab({
    super.key,
    this.displayName,
    this.companyName,
    this.actions = const [],
  });

  /// Overrides the account name (for example a provider's listed name).
  final String? displayName;

  /// Overrides the company stored on the account.
  final String? companyName;

  /// Rows shown above Log out, such as "Edit company profile".
  final List<AccountAction> actions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final user = ref.watch(currentUserProvider);
    final custom = displayName?.trim() ?? '';
    final name =
        custom.isNotEmpty ? custom : (user?.fullName ?? l10n.homeFallbackName);
    final company = (companyName ?? user?.companyName ?? '').trim();
    final email = user?.email.trim() ?? '';
    final phone = user?.phoneNumber.trim() ?? '';

    final details = [
      if (email.isNotEmpty)
        _DetailRow(
          icon: Icons.mail_outline_rounded,
          label: l10n.accountEmailLabel,
          value: email,
        ),
      if (phone.isNotEmpty)
        _DetailRow(
          icon: Icons.phone_outlined,
          label: l10n.accountPhoneLabel,
          value: phone,
        ),
      if (company.isNotEmpty)
        _DetailRow(
          icon: Icons.business_outlined,
          label: l10n.accountCompanyLabel,
          value: company,
        ),
    ];

    return SpTabPage(
      children: [
        SpTabHeading(l10n.navAccount),
        const SizedBox(height: 20),
        Row(
          children: [
            _Avatar(name: name),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    key: const Key('account_name'),
                    style: AppTheme.text(
                      size: 18,
                      weight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                      height: 1.4,
                    ),
                  ),
                  if (user != null)
                    Text(
                      user.role.label(l10n),
                      style: AppTheme.text(
                        size: 14,
                        color: AppTheme.textSecondary,
                        height: 1.5,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        if (details.isNotEmpty) ...[
          const SizedBox(height: 24),
          _Group(children: details),
        ],
        if (actions.isNotEmpty) ...[
          const SizedBox(height: 16),
          _Group(
            children: [
              for (final action in actions)
                _ActionRow(
                  key: action.key,
                  icon: action.icon,
                  label: action.label,
                  onTap: action.onTap,
                ),
            ],
          ),
        ],
        const SizedBox(height: 16),
        _Group(
          children: [
            _ActionRow(
              key: const Key('account_log_out_button'),
              icon: Icons.logout_rounded,
              label: l10n.homeLogOut,
              color: AppTheme.errorDeep,
              showChevron: false,
              onTap: () async {
                await ref.read(authProvider.notifier).logout();
                if (context.mounted) context.go('/login');
              },
            ),
          ],
        ),
      ],
    );
  }
}

/// Round initials mark beside the account name.
class _Avatar extends StatelessWidget {
  const _Avatar({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final words =
        name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    final initials = [
      if (words.isNotEmpty) words.first.characters.first,
      if (words.length > 1) words.last.characters.first,
    ].join().toUpperCase();

    return ExcludeSemantics(
      child: Container(
        width: 56,
        height: 56,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: AppTheme.primarySoft,
          shape: BoxShape.circle,
        ),
        child: Text(
          initials,
          textScaler: TextScaler.noScaling,
          style: AppTheme.text(
            size: 20,
            weight: FontWeight.w700,
            color: AppTheme.onPrimarySoft,
          ),
        ),
      ),
    );
  }
}

/// A white card of rows separated by hairlines.
class _Group extends StatelessWidget {
  const _Group({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusCard),
        side: const BorderSide(color: AppTheme.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const Divider(indent: 48, height: 1),
            children[i],
          ],
        ],
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.color = AppTheme.textPrimary,
    this.showChevron = true,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        focusColor: AppTheme.primarySoft,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Icon(icon, size: 20, color: color),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: AppTheme.text(
                      size: 15.5,
                      weight: FontWeight.w600,
                      color: color,
                      height: 1.4,
                    ),
                  ),
                ),
                if (showChevron)
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 22,
                    color: AppTheme.textSecondary,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Icon(icon, size: 20, color: AppTheme.textSecondary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: AppTheme.text(
                      size: 13,
                      color: AppTheme.textSecondary,
                      height: 1.4,
                    ),
                  ),
                  Text(
                    value,
                    style: AppTheme.text(
                      size: 15,
                      weight: FontWeight.w500,
                      color: AppTheme.textPrimary,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
