import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/opportunity_provider.dart';
import '../../../app/router.dart';

class PostOpportunityScreen extends ConsumerStatefulWidget {
  const PostOpportunityScreen({super.key});

  @override
  ConsumerState<PostOpportunityScreen> createState() => _PostOpportunityScreenState();
}

class _PostOpportunityScreenState extends ConsumerState<PostOpportunityScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _hoursCtrl = TextEditingController();
  final _skillsCtrl = TextEditingController();

  String _category = 'Engineering';
  String _type = 'part-time';
  String _location = 'on-campus';
  bool _loading = false;
  String? _error;

  static const _categories = ['Design', 'Engineering', 'Marketing', 'Data', 'Other'];

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _hoursCtrl.dispose();
    _skillsCtrl.dispose();
    super.dispose();
  }

  Future<void> _post() async {
    if (!_formKey.currentState!.validate()) return;
    final user = ref.read(userProfileProvider).valueOrNull;
    if (user == null) return;

    setState(() { _loading = true; _error = null; });

    final skills = _skillsCtrl.text
        .split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();

    try {
      await ref.read(opportunityRepoProvider).postOpportunity({
        'title': _titleCtrl.text.trim(),
        'description': _descCtrl.text.trim(),
        'startupId': user.uid,
        'startupName': user.name,
        'category': _category,
        'skillsRequired': skills,
        'type': _type,
        'location': _location,
        'hoursPerWeek': _hoursCtrl.text.trim().isNotEmpty ? _hoursCtrl.text.trim() : null,
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('✓ Opportunity posted successfully!'),
          backgroundColor: AppColors.success,
        ));
        context.go(AppRoutes.home);
      }
    } catch (e) {
      setState(() { _error = 'Failed to post. Please try again.'; _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: const BackButton(), title: const Text('Post Opportunity')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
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
            const _Label(text: 'Opportunity title *'),
            TextFormField(
              controller: _titleCtrl,
              decoration: const InputDecoration(
                  hintText: 'e.g. Flutter Developer, Marketing Intern'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter a title' : null,
            ),
            const SizedBox(height: 20),
            const _Label(text: 'Description *'),
            TextFormField(
              controller: _descCtrl,
              maxLines: 5,
              decoration: const InputDecoration(
                  hintText: 'Describe what the intern will work on...'),
              validator: (v) => (v == null || v.trim().length < 20)
                  ? 'Please add a description (min 20 characters)' : null,
            ),
            const SizedBox(height: 20),
            const _Label(text: 'Category *'),
            DropdownButtonFormField<String>(
              value: _category,
              decoration: const InputDecoration(),
              items: _categories.map((c) =>
                  DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (v) => setState(() => _category = v!),
            ),
            const SizedBox(height: 20),
            Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const _Label(text: 'Type'),
                DropdownButtonFormField<String>(
                  value: _type,
                  decoration: const InputDecoration(),
                  items: const [
                    DropdownMenuItem(value: 'part-time', child: Text('Part-time')),
                    DropdownMenuItem(value: 'full-time', child: Text('Full-time')),
                  ],
                  onChanged: (v) => setState(() => _type = v!),
                ),
              ])),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const _Label(text: 'Location'),
                DropdownButtonFormField<String>(
                  value: _location,
                  decoration: const InputDecoration(),
                  items: const [
                    DropdownMenuItem(value: 'on-campus', child: Text('On-campus')),
                    DropdownMenuItem(value: 'remote', child: Text('Remote')),
                    DropdownMenuItem(value: 'hybrid', child: Text('Hybrid')),
                  ],
                  onChanged: (v) => setState(() => _location = v!),
                ),
              ])),
            ]),
            const SizedBox(height: 20),
            const _Label(text: 'Hours per week (optional)'),
            TextFormField(
              controller: _hoursCtrl,
              decoration: const InputDecoration(hintText: 'e.g. 8-10 hrs/week'),
            ),
            const SizedBox(height: 20),
            const _Label(text: 'Skills required (comma-separated)'),
            TextFormField(
              controller: _skillsCtrl,
              decoration: const InputDecoration(hintText: 'e.g. Flutter, Dart, Firebase'),
            ),
            const SizedBox(height: 36),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _loading ? null : _post,
                child: _loading
                    ? const SizedBox(height: 20, width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                    : const Text('Post Opportunity'),
              ),
            ),
            const SizedBox(height: 40),
          ]),
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;
  const _Label({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text, style: const TextStyle(fontSize: 14,
          fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
    );
  }
}