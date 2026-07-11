import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../opportunities/providers/opportunity_provider.dart';
import '../../../models/application_model.dart';

class ApplicationsScreen extends ConsumerStatefulWidget {
  const ApplicationsScreen({super.key});

  @override
  ConsumerState<ApplicationsScreen> createState() => _ApplicationsScreenState();
}

class _ApplicationsScreenState extends ConsumerState<ApplicationsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<ApplicationModel> _filter(List<ApplicationModel> all, String tab) {
    switch (tab) {
      case 'Applied': return all.where((a) => a.status == ApplicationModel.applied).toList();
      case 'Interview': return all.where((a) => a.status == ApplicationModel.shortlisted).toList();
      case 'Accepted': return all.where((a) => a.status == ApplicationModel.accepted).toList();
      default: return all;
    }
  }

  @override
  Widget build(BuildContext context) {
    final applicationsAsync = ref.watch(myApplicationsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Applications'),
        automaticallyImplyLeading: false,
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.primary,
          dividerColor: Colors.transparent,
          tabs: const [
            Tab(text: 'Applied'), Tab(text: 'Interview'),
            Tab(text: 'Accepted'), Tab(text: 'All'),
          ],
        ),
      ),
      body: applicationsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (all) {
          final tabs = ['Applied', 'Interview', 'Accepted', 'All'];
          return TabBarView(
            controller: _tabController,
            children: tabs.map((tab) {
              final filtered = _filter(all, tab);
              if (filtered.isEmpty) return _EmptyState(tab: tab);
              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                itemCount: filtered.length,
                itemBuilder: (_, i) => _ApplicationCard(application: filtered[i]),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}

class _ApplicationCard extends StatelessWidget {
  final ApplicationModel application;
  const _ApplicationCard({required this.application});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.go('/opportunity/${application.opportunityId}'),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFF0EFF8)),
        ),
        child: Row(children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.rocket_launch_outlined,
                color: AppColors.primary, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(application.opportunityTitle,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary),
                maxLines: 1, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 2),
            Text(application.startupName,
                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
            const SizedBox(height: 6),
            Text('Applied ${application.timeAgo}',
                style: const TextStyle(fontSize: 11, color: AppColors.textHint)),
          ])),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: application.statusColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(application.statusLabel,
                style: TextStyle(color: application.statusColor,
                    fontSize: 11, fontWeight: FontWeight.w600)),
          ),
        ]),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String tab;
  const _EmptyState({required this.tab});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Icon(Icons.folder_open_outlined, size: 64, color: AppColors.textHint),
        const SizedBox(height: 16),
        Text(tab == 'All' ? "You haven't applied to anything yet."
            : "No applications in '$tab'.",
            style: const TextStyle(color: AppColors.textSecondary),
            textAlign: TextAlign.center),
        const SizedBox(height: 12),
        TextButton(
          onPressed: () => context.go('/explore'),
          child: const Text('Browse opportunities'),
        ),
      ]),
    );
  }
}