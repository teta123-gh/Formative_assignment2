import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../models/application_model.dart';

class ApplicationRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> apply({
    required String opportunityId,
    required String opportunityTitle,
    required String startupId,
    required String startupName,
    required String studentId,
    required String studentName,
    String? coverLetter,
  }) async {
    final existing = await _db
        .collection('applications')
        .where('opportunityId', isEqualTo: opportunityId)
        .where('studentId', isEqualTo: studentId)
        .get();

    if (existing.docs.isNotEmpty) {
      throw Exception('You have already applied to this opportunity.');
    }

    await _db.collection('applications').add({
      'opportunityId': opportunityId,
      'opportunityTitle': opportunityTitle,
      'startupId': startupId,
      'startupName': startupName,
      'studentId': studentId,
      'studentName': studentName,
      'coverLetter': coverLetter,
      'status': ApplicationModel.applied,
      'appliedAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    await _db.collection('opportunities').doc(opportunityId).update({
      'applicationCount': FieldValue.increment(1),
    });
  }

  Stream<List<ApplicationModel>> getStudentApplications(String studentId) {
    return _db
        .collection('applications')
        .where('studentId', isEqualTo: studentId)
        .orderBy('appliedAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(ApplicationModel.fromFirestore).toList());
  }

  Future<bool> hasApplied(String opportunityId, String studentId) async {
    final snap = await _db
        .collection('applications')
        .where('opportunityId', isEqualTo: opportunityId)
        .where('studentId', isEqualTo: studentId)
        .get();
    return snap.docs.isNotEmpty;
  }
}