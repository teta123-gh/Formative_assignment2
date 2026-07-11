import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../auth/providers/auth_provider.dart';
import '../../opportunities/providers/opportunity_provider.dart';
import '../../../app/router.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(userProfileProvider);
    final applicationsAsync = ref.watch(myApplicationsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        automaticallyImplyLeading: false,
        actions: [IconButton(icon: const Icon(Icons.settings_outlined), onPressed: () {})],
      ),
      body: userAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (user) {
          if (user == null) return const Center(child: Text('No user data.'));
          final totalApplications = applicationsAsync.valueOrNull?.length ?? 0;
          final shortlisted = applicationsAsync.valueOrNull
                  ?.where((a) => a.status == 'shortlisted' || a.status == 'accepted')
                  .length ?? 0;
          final accepted = applicationsAsync.valueOrNull
                  ?.where((a) => a.status == 'accepted').length ?? 0;

          return SingleChildScrollView(
            child: Column(children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                child: Column(children: [
                  CircleAvatar(
                    radius: 44,
                    backgroundColor: AppColors.primaryLight,
                    child: Text(
                      user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
                      style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w700,
                          color: AppColors.primary),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(user.name, style: const TextStyle(fontSize: 20,
                      fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
                  const SizedBox(height: 4),
                  Text(user.email, style: const TextStyle(
                      fontSize: 13, color: AppColors.textSecondary)),
                  const SizedBox(height: 20),
                  if (user.isStudent)
                    Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                      _StatBox(value: '$totalApplications', label: 'Applications'),
                      _VDivider(),
                      _StatBox(value: '$shortlisted', label: 'Shortlisted'),
                      _VDivider(),
                      _StatBox(value: '$accepted', label: 'Accepted'),
                    ]),
                ]),
              ),
              const Divider(height: 1),
              if (user.skills.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: Row(children: [
                    const Text('Skills & Interests', style: TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w700)),
                    const Spacer(),
                    TextButton(onPressed: () {}, child: const Text('Edit')),
                  ]),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  child: Wrap(spacing: 8, runSpacing: 8,
                      children: user.skills.map((s) => Chip(label: Text(s))).toList()),
                ),
                const Divider(height: 1),
              ],
              _MenuItem(icon: Icons.person_outline, label: 'My Profile', onTap: () {}),
              _MenuItem(icon: Icons.bookmark_outline, label: 'Saved Opportunities', onTap: () {}),
              _MenuItem(icon: Icons.notifications_outlined, label: 'Notifications', onTap: () {}),
              _MenuItem(icon: Icons.help_outline, label: 'Help & Support', onTap: () {}),
              if (user.isStartup) ...[
                const Divider(height: 1),
                _MenuItem(
                  icon: Icons.add_circle_outline,
                  label: 'Post New Opportunity',
                  color: AppColors.primary,
                  onTap: () => context.go(AppRoutes.postOpportunity),
                ),
              ],
              const Divider(height: 1),
              _MenuItem(
                icon: Icons.logout_rounded,
                label: 'Logout',
                color: AppColors.error,
                onTap: () async {
                  await ref.read(authRepositoryProvider).signOut();
                  if (context.mounted) context.go(AppRoutes.login);
                },
              ),
              const SizedBox(height: 60),
            ]),
          );
        },
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String value;
  final String label;
  const _StatBox({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800,
          color: AppColors.textPrimary)),
      const SizedBox(height: 4),
      Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
    ]);
  }
}

class _VDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(height: 36, width: 1, color: const Color(0xFFE5E7EB));
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;
  final VoidCallback onTap;

  const _MenuItem({required this.icon, required this.label,
      required this.onTap, this.color});

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.textPrimary;
    return ListTile(
      leading: Icon(icon, color: c, size: 22),
      title: Text(label, style: TextStyle(fontSize: 14,
          fontWeight: FontWeight.w500, color: c)),
      trailing: const Icon(Icons.chevron_right_rounded,
          color: AppColors.textHint, size: 20),
      onTap: onTap,
    );
  }
}