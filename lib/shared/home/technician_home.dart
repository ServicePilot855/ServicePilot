import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:service_pilot/core/auth/auth_provider.dart';
import 'package:service_pilot/core/constants/app_roles.dart';
import 'package:service_pilot/features/providers/providers/provider_provider.dart';
import 'package:service_pilot/features/providers/services/independent_profile_service.dart';
import 'package:service_pilot/l10n/l10n.dart';
import 'package:service_pilot/shared/home/provider_home_tabs.dart';
import 'package:service_pilot/shared/home/home_widgets.dart';

/// Independent technician home: Jobs, Quotes, Services and Account tabs.
class TechnicianHome extends ConsumerWidget {
  const TechnicianHome({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final canEditProfile =
        user != null && user.isIndependentTechnician && !user.isSuspended;
    final technician = canEditProfile
        ? ref.watch(editableIndependentProfileProvider(user)).valueOrNull
        : null;

    final resolvedId = ref.watch(currentProviderIdProvider);
    final providerId = resolvedId.isNotEmpty
        ? resolvedId
        : (user?.id.isNotEmpty == true ? user!.id : 'prov-virak-ac');
    final providerName = technician?.displayName ??
        (user?.fullName.isNotEmpty == true ? user!.fullName : 'Virak Chan');

    return ProviderHomeTabs(
      role: AppRole.independentProvider,
      providerId: providerId,
      providerName: providerName,
      displayName: technician?.displayName,
      accountActions: [
        if (canEditProfile)
          AccountAction(
            key: const Key('account_edit_profile_button'),
            label: context.l10n.technicianProfileEdit,
            icon: Icons.edit_outlined,
            onTap: () => context.push('/home/technician/profile'),
          ),
      ],
    );
  }
}
