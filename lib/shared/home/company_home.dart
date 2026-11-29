import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_pilot/core/auth/auth_provider.dart';
import 'package:service_pilot/core/constants/app_roles.dart';
import 'package:service_pilot/features/providers/providers/provider_provider.dart';
import 'package:service_pilot/features/providers/services/company_profile_service.dart';
import 'package:service_pilot/features/providers/widgets/invite_technician_dialog.dart';
import 'package:service_pilot/l10n/l10n.dart';
import 'package:service_pilot/shared/home/provider_home_tabs.dart';
import 'package:service_pilot/shared/home/home_widgets.dart';

/// Service company home: Jobs, Quotes, Services and Account tabs.
class CompanyHome extends ConsumerWidget {
  const CompanyHome({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final canEditProfile = user != null && user.isCompany && !user.isSuspended;
    final company = canEditProfile
        ? ref.watch(editableCompanyProfileProvider(user)).valueOrNull
        : null;

    final resolvedId = ref.watch(currentProviderIdProvider);
    final providerId = resolvedId.isNotEmpty
        ? resolvedId
        : (user?.id.isNotEmpty == true ? user!.id : 'prov-fixco-company');
    final providerName = company?.displayName ??
        user?.companyName ??
        (user?.fullName.isNotEmpty == true
            ? user!.fullName
            : 'Phnom Penh Fix Co.');

    return ProviderHomeTabs(
      role: AppRole.company,
      providerId: providerId,
      providerName: providerName,
      companyName: company?.displayName,
      accountActions: [
        if (canEditProfile) ...[
          AccountAction(
            key: const Key('account_edit_profile_button'),
            label: context.l10n.companyProfileEdit,
            icon: Icons.edit_outlined,
            onTap: () => context.push('/home/company/profile'),
          ),
          AccountAction(
            key: const Key('company_invite_technician_button'),
            label: context.l10n.companyInviteTechnicianButton,
            icon: Icons.person_add_alt_1_outlined,
            onTap: () => InviteTechnicianDialog.show(
              context,
              actor: user,
              companyId: providerId,
              companyName: providerName,
            ),
          ),
        ],
      ],
    );
  }
}
