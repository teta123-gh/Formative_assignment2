import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../providers/opportunity_provider.dart';
import '../../auth/providers/auth_provider.dart';

class OpportunityDetailScreen extends ConsumerWidget {
  final String opportunityId;
  const OpportunityDetailScreen({super.key, required this.opportunityId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final oppAsync = ref.watch(opportunityDetailProvider(opportunityId));
    final hasAppliedAsync = ref.watch(hasAppliedProvider(opportunityId));
    final userAsync = ref.watch(userProfileProvider);

    return Scaffold(
      appBar: AppBar(leading: const BackButton(), title: const Text('Opportunity Details')),
      body: oppAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (opp) {
          if (opp == null) return const Center(child: Text('Not found.'));
          final isStudent = userAsync.valueOrNull?.isStudent ?? true;
          final alreadyApplied = hasAppliedAsync.valueOrNull ?? false;

          return Column(children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Container(
                      width: 52, height: 52,
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: const Icon(Icons.rocket_launch_outlined,
                          color: AppColors.primary, size: 26),
                    ),
                    const SizedBox(width: 14),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(opp.title, style: const TextStyle(fontSize: 18,
                          fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
                      Text(opp.startupName, style: const TextStyle(
                          color: AppColors.textSecondary, fontSize: 13)),
                    ])),
                  ]),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8, runSpacing: 8,
                    children: opp.skillsRequired.map((skill) =>
                        Chip(label: Text(skill),
                            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap))
                        .toList(),
                  ),
                  const SizedBox(height: 20),
                  _DetailRow(icon: Icons.access_time_outlined,
                      label: '${opp.typeLabel}${opp.hoursPerWeek != null ? ' (${opp.hoursPerWeek})' : ''}'),
                  const SizedBox(height: 10),
                  _DetailRow(icon: Icons.location_on_outlined, label: opp.locationLabel),
                  const SizedBox(height: 10),
                  _DetailRow(icon: Icons.calendar_today_outlined,
                      label: 'Posted ${opp.timeAgo}'),
                  const SizedBox(height: 10),
                  _DetailRow(icon: Icons.people_outline,
                      label: '${opp.applicationCount} applicant${opp.applicationCount != 1 ? 's' : ''}'),
                  const SizedBox(height: 24),
                  const Divider(),
                  const SizedBox(height: 16),
                  const Text('About', style: TextStyle(fontSize: 16,
                      fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                  const SizedBox(height: 10),
                  Text(opp.description, style: const TextStyle(
                      fontSize: 14, color: AppColors.textSecondary, height: 1.7)),
                  if (opp.skillsRequired.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    const Text('Skills required', style: TextStyle(fontSize: 16,
                        fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8, runSpacing: 8,
                      children: opp.skillsRequired.map((skill) => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(skill, style: const TextStyle(
                            color: AppColors.primary, fontSize: 13,
                            fontWeight: FontWeight.w500)),
                      )).toList(),
                    ),
                  ],
                  const SizedBox(height: 40),
                ]),
              ),
            ),
            if (isStudent)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: alreadyApplied || !opp.isActive
                        ? null : () => context.go('/apply/${opp.id}'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: alreadyApplied
                          ? AppColors.success : AppColors.primary,
                      disabledBackgroundColor: alreadyApplied
                          ? AppColors.success.withOpacity(0.7) : AppColors.textHint,
                    ),
                    child: Text(
                      alreadyApplied ? '✓ Already Applied'
                          : opp.isActive ? 'Apply Now' : 'Opportunity Closed',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ),
          ]);
        },
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  const _DetailRow({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Icon(icon, size: 18, color: AppColors.textSecondary),
      const SizedBox(width: 10),
      Text(label, style: const TextStyle(fontSize: 14, color: AppColors.textSecondary)),
    ]);
  }
}