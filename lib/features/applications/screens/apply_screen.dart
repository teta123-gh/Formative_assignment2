import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../auth/providers/auth_provider.dart';
import '../../opportunities/providers/opportunity_provider.dart';

class ApplyScreen extends ConsumerStatefulWidget {
  final String opportunityId;
  const ApplyScreen({super.key, required this.opportunityId});

  @override
  ConsumerState<ApplyScreen> createState() => _ApplyScreenState();
}

class _ApplyScreenState extends ConsumerState<ApplyScreen> {
  final _coverLetterCtrl = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _coverLetterCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final user = ref.read(userProfileProvider).valueOrNull;
    final opp = ref.read(opportunityDetailProvider(widget.opportunityId)).valueOrNull;
    if (user == null || opp == null) return;

    setState(() { _loading = true; _error = null; });

    try {
      await ref.read(applicationRepoProvider).apply(
        opportunityId: opp.id,
        opportunityTitle: opp.title,
        startupId: opp.startupId,
        startupName: opp.startupName,
        studentId: user.uid,
        studentName: user.name,
        coverLetter: _coverLetterCtrl.text.trim().isNotEmpty
            ? _coverLetterCtrl.text.trim() : null,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('✓ Application submitted successfully!'),
          backgroundColor: AppColors.success,
        ));
        context.go('/opportunity/${widget.opportunityId}');
      }
    } catch (e) {
      setState(() {
        _error = e.toString().replaceAll('Exception: ', '');
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final oppAsync = ref.watch(opportunityDetailProvider(widget.opportunityId));

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => context.go('/opportunity/${widget.opportunityId}'),
        ),
        title: const Text('Apply'),
      ),
      body: oppAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (opp) {
          if (opp == null) return const Center(child: Text('Not found'));
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(children: [
                  Container(
                    width: 44, height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.rocket_launch_outlined,
                        color: AppColors.primary, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(opp.title, style: const TextStyle(
                        fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                    Text(opp.startupName, style: const TextStyle(
                        fontSize: 12, color: AppColors.textSecondary)),
                  ])),
                ]),
              ),
              const SizedBox(height: 28),
              if (_error != null) ...[
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.error.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(_error!, style: const TextStyle(color: AppColors.error)),
                ),
                const SizedBox(height: 16),
              ],
              const Text('Cover letter (optional)', style: TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
              const SizedBox(height: 6),
              const Text('Tell the startup why you\'re a great fit.',
                  style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
              const SizedBox(height: 12),
              TextField(
                controller: _coverLetterCtrl,
                maxLines: 8,
                maxLength: 500,
                decoration: InputDecoration(
                  hintText: 'Hi, I am excited to apply for this role because...',
                  alignLabelWithHint: true,
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.primary, width: 2),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading ? null : _submit,
                  child: _loading
                      ? const SizedBox(height: 20, width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                      : const Text('Submit Application'),
                ),
              ),
            ]),
          );
        },
      ),
    );
  }
}