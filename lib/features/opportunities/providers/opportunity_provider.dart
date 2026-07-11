import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/opportunity_repository.dart';
import '../../applications/data/application_repository.dart';
import '../../../models/opportunity_model.dart';
import '../../../models/application_model.dart';
import '../../auth/providers/auth_provider.dart';

final opportunityRepoProvider = Provider<OpportunityRepository>((ref) {
  return OpportunityRepository();
});

final applicationRepoProvider = Provider<ApplicationRepository>((ref) {
  return ApplicationRepository();
});

final selectedCategoryProvider = StateProvider<String>((ref) => 'All');
final searchQueryProvider = StateProvider<String>((ref) => '');

final opportunitiesProvider = StreamProvider<List<OpportunityModel>>((ref) {
  final category = ref.watch(selectedCategoryProvider);
  return ref.read(opportunityRepoProvider).getOpportunities(
    category: category == 'All' ? null : category,
  );
});

final searchResultsProvider = StreamProvider<List<OpportunityModel>>((ref) {
  final query = ref.watch(searchQueryProvider);
  if (query.trim().isEmpty) return Stream.value([]);
  return ref.read(opportunityRepoProvider).search(query);
});

final opportunityDetailProvider =
    FutureProvider.family<OpportunityModel?, String>((ref, id) async {
  return ref.read(opportunityRepoProvider).getOpportunity(id);
});

final myApplicationsProvider = StreamProvider<List<ApplicationModel>>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return Stream.value([]);
  return ref.read(applicationRepoProvider).getStudentApplications(uid);
});

final hasAppliedProvider =
    FutureProvider.family<bool, String>((ref, opportunityId) async {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return false;
  return ref.read(applicationRepoProvider).hasApplied(opportunityId, uid);
});