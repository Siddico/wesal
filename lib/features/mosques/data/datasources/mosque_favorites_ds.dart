import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:wassal/features/mosques/data/models/mosque_model.dart';

class MosqueFavoritesDs {
  final FirebaseFirestore firestore;
  MosqueFavoritesDs(this.firestore);

  CollectionReference<Map<String, dynamic>> get _mosques =>
      firestore.collection('mosques');

  Future<bool> isMosqueSaved(String userId, String mosqueId) async {
    try {
      final doc = await firestore
          .collection('users')
          .doc(userId)
          .collection('savedMosques')
          .doc(mosqueId)
          .get();
      return doc.exists;
    } catch (_) {
      return false;
    }
  }

  Future<bool> toggleSavedMosque(String userId, String mosqueId) async {
    final ref = firestore
        .collection('users')
        .doc(userId)
        .collection('savedMosques')
        .doc(mosqueId);
    if ((await ref.get()).exists) {
      await ref.delete();
      return false;
    }
    await ref.set({'mosqueId': mosqueId, 'savedAt': FieldValue.serverTimestamp()});
    return true;
  }

  Future<List<MosqueModel>> getMosquesByIds(List<String> ids) async {
    if (ids.isEmpty) return const <MosqueModel>[];
    final mosques = <MosqueModel>[];
    for (var i = 0; i < ids.length; i += 30) {
      final chunk = ids.sublist(i, i + 30 > ids.length ? ids.length : i + 30);
      final qs = await _mosques
          .where(FieldPath.documentId, whereIn: chunk)
          .where('status', isEqualTo: 'approved')
          .get();
      for (final doc in qs.docs) {
        mosques.add(MosqueModel.fromJson({...doc.data(), 'id': doc.id}));
      }
    }
    return mosques;
  }

  Stream<List<MosqueModel>> getSavedMosquesStream(String userId) {
    return firestore
        .collection('users')
        .doc(userId)
        .collection('savedMosques')
        .orderBy('savedAt', descending: true)
        .limit(50)
        .snapshots()
        .asyncMap((snap) => getMosquesByIds(snap.docs.map((d) => d.id).toList()));
  }

  Future<void> mergeLocalFavorites(String userId, List<String> mosqueIds) async {
    if (mosqueIds.isEmpty) return;
    final batch = firestore.batch();
    final col = firestore.collection('users').doc(userId).collection('savedMosques');
    for (final id in mosqueIds) {
      batch.set(
        col.doc(id),
        {'mosqueId': id, 'savedAt': FieldValue.serverTimestamp()},
        SetOptions(merge: true),
      );
    }
    await batch.commit();
  }

  Future<String> getCreatorName(String userId) async {
    try {
      final doc = await firestore.collection('users').doc(userId).get();
      if (doc.exists) {
        final name = doc.data()?['name'] as String?;
        return (name == null || name.trim().isEmpty) ? 'مستخدم' : name;
      }
      return 'مستخدم';
    } catch (_) {
      return 'مستخدم';
    }
  }
}
