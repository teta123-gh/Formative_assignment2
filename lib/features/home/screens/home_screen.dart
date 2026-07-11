import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../auth/providers/auth_provider.dart';
import '../../opportunities/providers/opportunity_provider.dart';
import '../../../models/opportunity_model.dart';
import '../../../app/router.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(userProfileProvider);
    final opportunitiesAsync = ref.watch(opportunitiesProvider);
    final firstName = userAsync.valueOrNull?.firstName ?? 'there';

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Hello, $firstName 👋',
                              style: const TextStyle(fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                  letterSpacing: -0.3)),
                          const SizedBox(height: 3),
                          const Text('Find meaningful ways to contribute.',
                              style: TextStyle(
                                  color: AppColors.textSecondary, fontSize: 13)),
                        ],
                      ),
                    ),
                    _AvatarBadge(name: userAsync.valueOrNull?.name),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: GestureDetector(
                  onTap: () => context.go(AppRoutes.explore),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE5E7EB)),
                    ),
                    child: const Row(children: [
                      Icon(Icons.search_rounded, color: AppColors.textHint, size: 20),
                      SizedBox(width: 10),
                      Text('Search opportunities...',
                          style: TextStyle(color: AppColors.textHint, fontSize: 14)),
                      Spacer(),
                      Icon(Icons.tune_rounded, color: AppColors.textHint, size: 18),
                    ]),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Recommended',
                        style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary)),
                    TextButton(
                      onPressed: () => context.go(AppRoutes.explore),
                      child: const Text('See all'),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 188,
                child: opportunitiesAsync.when(
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Center(child: Text('$e')),
                  data: (opps) => opps.isEmpty
                      ? const Center(child: Text('No opportunities yet.',
                          style: TextStyle(color: AppColors.textHint)))
                      : ListView.builder(
                          padding: const EdgeInsets.only(left: 20),
                          scrollDirection: Axis.horizontal,
                          itemCount: opps.take(6).length,
                          itemBuilder: (_, i) => _FeaturedCard(opportunity: opps[i]),
                        ),
                ),
              ),
            ),
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, 28, 20, 16),
                child: Text('Browse by category',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary)),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _CategoryRow(ref: ref, ctx: context),
              ),
            ),
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, 28, 20, 12),
                child: Text('Recent opportunities',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary)),
              ),
            ),
            opportunitiesAsync.when(
              loading: () => const SliverToBoxAdapter(
                  child: Center(child: CircularProgressIndicator())),
              error: (e, _) => SliverToBoxAdapter(child: Text('$e')),
              data: (opps) => SliverList(
                delegate: SliverChildBuilderDelegate(
                  (_, i) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _OpportunityTile(opportunity: opps[i]),
                  ),
                  childCount: opps.length,
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
    );
  }
}

class _AvatarBadge extends StatelessWidget {
  final String? name;
  const _AvatarBadge({this.name});

  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      CircleAvatar(
        radius: 22,
        backgroundColor: AppColors.primaryLight,
        child: Text(
          name?.isNotEmpty == true ? name![0].toUpperCase() : 'U',
          style: const TextStyle(color: AppColors.primary,
              fontWeight: FontWeight.w700, fontSize: 16),
        ),
      ),
      Positioned(
        right: 1, top: 1,
        child: Container(
          width: 10, height: 10,
          decoration: BoxDecoration(
            color: AppColors.success, shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
          ),
        ),
      ),
    ]);
  }
}

class _FeaturedCard extends StatelessWidget {
  final OpportunityModel opportunity;
  const _FeaturedCard({required this.opportunity});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.go('/opportunity/${opportunity.id}'),
      child: Container(
        width: 265,
        margin: const EdgeInsets.only(right: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: AppColors.featuredGradient,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.rocket_launch_outlined,
                    color: Colors.white, size: 18),
              ),
              const SizedBox(width: 8),
              Expanded(child: Text(opportunity.startupName,
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                  overflow: TextOverflow.ellipsis)),
              const Icon(Icons.bookmark_border, color: Colors.white70, size: 20),
            ]),
            const SizedBox(height: 12),
            Text(opportunity.title,
                style: const TextStyle(color: Colors.white, fontSize: 16,
                    fontWeight: FontWeight.w700),
                maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6, runSpacing: 4,
              children: opportunity.skillsRequired.take(3).map((skill) =>
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(skill,
                      style: const TextStyle(color: Colors.white, fontSize: 11)),
                )).toList(),
            ),
            const Spacer(),
            Text('${opportunity.typeLabel} • ${opportunity.timeAgo}',
                style: const TextStyle(color: Colors.white70, fontSize: 11)),
          ],
        ),
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  final WidgetRef ref;
  final BuildContext ctx;
  const _CategoryRow({required this.ref, required this.ctx});

  static const _cats = [
    {'label': 'Design', 'icon': Icons.palette_outlined, 'color': AppColors.catDesign},
    {'label': 'Engineering', 'icon': Icons.code_outlined, 'color': AppColors.catEngineering},
    {'label': 'Marketing', 'icon': Icons.campaign_outlined, 'color': AppColors.catMarketing},
    {'label': 'Data', 'icon': Icons.bar_chart_outlined, 'color': AppColors.catData},
    {'label': 'Other', 'icon': Icons.grid_view_outlined, 'color': AppColors.catOther},
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: _cats.map((cat) {
        final color = cat['color'] as Color;
        final icon = cat['icon'] as IconData;
        final label = cat['label'] as String;
        return GestureDetector(
          onTap: () {
            ref.read(selectedCategoryProvider.notifier).state = label;
            ctx.go(AppRoutes.explore);
          },
          child: Column(children: [
            Container(
              width: 54, height: 54,
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 6),
            Text(label, style: const TextStyle(fontSize: 11,
                color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
          ]),
        );
      }).toList(),
    );
  }
}

class _OpportunityTile extends StatelessWidget {
  final OpportunityModel opportunity;
  const _OpportunityTile({required this.opportunity});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.go('/opportunity/${opportunity.id}'),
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
            width: 46, height: 46,
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(Icons.rocket_launch_outlined,
                color: AppColors.primary, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(opportunity.title,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary),
                  maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 2),
              Text(opportunity.startupName,
                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              const SizedBox(height: 6),
              Row(children: [
                _MiniTag(label: opportunity.typeLabel),
                const SizedBox(width: 6),
                _MiniTag(label: opportunity.locationLabel),
              ]),
            ]),
          ),
          const Icon(Icons.bookmark_border, color: AppColors.textHint, size: 20),
        ]),
      ),
    );
  }
}

class _MiniTag extends StatelessWidget {
  final String label;
  const _MiniTag({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.background, borderRadius: BorderRadius.circular(6),
      ),
      child: Text(label,
          style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
    );
  }
}