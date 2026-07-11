import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../models/opportunity_model.dart';

class OpportunityRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<List<OpportunityModel>> getOpportunities({String? category}) {
    Query<Map<String, dynamic>> query = _db
        .collection('opportunities')
        .where('isActive', isEqualTo: true)
        .orderBy('postedAt', descending: true);

    if (category != null && category != 'All') {
      query = query.where('category', isEqualTo: category);
    }

    return query.snapshots().map((snapshot) =>
        snapshot.docs.map(OpportunityModel.fromFirestore).toList());
  }

  Future<OpportunityModel?> getOpportunity(String id) async {
    final doc = await _db.collection('opportunities').doc(id).get();
    if (!doc.exists) return null;
    return OpportunityModel.fromFirestore(doc);
  }

  Future<String> postOpportunity(Map<String, dynamic> data) async {
    final doc = await _db.collection('opportunities').add({
      ...data,
      'postedAt': FieldValue.serverTimestamp(),
      'isActive': true,
      'applicationCount': 0,
    });
    return doc.id;
  }

  Stream<List<OpportunityModel>> search(String query) {
    final lower = query.toLowerCase();
    return _db
        .collection('opportunities')
        .where('isActive', isEqualTo: true)
        .snapshots()
        .map((snap) => snap.docs
            .map(OpportunityModel.fromFirestore)
            .where((o) =>
                o.title.toLowerCase().contains(lower) ||
                o.startupName.toLowerCase().contains(lower) ||
                o.category.toLowerCase().contains(lower) ||
                o.skillsRequired.any((s) => s.toLowerCase().contains(lower)))
            .toList());
  }
}