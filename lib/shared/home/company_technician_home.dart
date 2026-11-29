import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_pilot/core/auth/auth_provider.dart';
import 'package:service_pilot/core/constants/app_roles.dart';
import 'package:service_pilot/features/bookings/widgets/technician_job_list.dart';
import 'package:service_pilot/l10n/l10n.dart';
import 'package:service_pilot/shared/home/home_widgets.dart';
import 'package:service_pilot/shared/widgets/sp_layout.dart';
import 'package:service_pilot/shared/widgets/sp_tabs.dart';

/// Company technician home: the jobs assigned to the signed-in technician
/// (TECHJOB-1 / SCRUM-100) and an Account tab.
class CompanyTechnicianHome extends ConsumerWidget {
  const CompanyTechnicianHome({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final canViewJobs =
        ref.watch(currentUserProvider)?.canViewAssignedJobs ?? false;

    return SpTabScaffold(
      tabs: [
        SpTab(
          id: 'jobs',
          icon: Icons.assignment_outlined,
          selectedIcon: Icons.assignment_rounded,
          label: l10n.navJobs,
          builder: (_) => SpTabPage(
            children: [
              const HomeGreetingHeader(role: AppRole.companyTechnician),
              const SizedBox(height: 24),
              if (canViewJobs)
                const TechnicianJobList()
              else
                SpNotice(
                  icon: Icons.hourglass_top_rounded,
                  tone: SpTone.waiting,
                  message: l10n.homeComingSoonNotice,
                ),
            ],
          ),
        ),
        SpTab(
          id: 'account',
          icon: Icons.person_outline_rounded,
          selectedIcon: Icons.person_rounded,
          label: l10n.navAccount,
          builder: (_) => const AccountTab(),
        ),
      ],
    );
  }
}
