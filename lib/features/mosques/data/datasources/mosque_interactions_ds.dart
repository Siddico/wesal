import 'package:cloud_firestore/cloud_firestore.dart';

class MosqueInteractionsDs {
  final FirebaseFirestore firestore;
  MosqueInteractionsDs(this.firestore);

  CollectionReference<Map<String, dynamic>> get _mosques =>
      firestore.collection('mosques');

  Future<void> submitRating(String mosqueId, double rating, String userId) async {
    if (rating < 1 || rating > 5) {
      throw ArgumentError('Rating must be between 1 and 5');
    }
    try {
      final mosqueRef = _mosques.doc(mosqueId);
      final ratingRef = mosqueRef.collection('ratings').doc(userId);
      await firestore.runTransaction((tx) async {
        final mosqueSnap = await tx.get(mosqueRef);
        if (!mosqueSnap.exists || mosqueSnap.data() == null) {
          throw Exception('Mosque not found');
        }
        final ratingSnap = await tx.get(ratingRef);
        final data = mosqueSnap.data()!;
        final oldCount = (data['ratingsCount'] as num?)?.toInt() ?? 0;
        final oldRating = (data['rating'] as num?)?.toDouble() ?? 0.0;
        final oldSum =
            (data['ratingSum'] as num?)?.toDouble() ?? (oldRating * oldCount);

        final int newCount;
        final double newSum;
        if (ratingSnap.exists && ratingSnap.data() != null) {
          final prev = (ratingSnap.data()!['rating'] as num?)?.toDouble() ?? 0.0;
          newCount = oldCount == 0 ? 1 : oldCount;
          newSum = oldSum + (rating - prev);
        } else {
          newCount = oldCount + 1;
          newSum = oldSum + rating;
        }
        final clamped = newSum < 0 ? 0.0 : newSum;
        final avg = double.parse((clamped / newCount).toStringAsFixed(2));
        tx.set(ratingRef, {
          'userId': userId,
          'rating': rating,
          'updatedAt': FieldValue.serverTimestamp(),
        });
        tx.update(mosqueRef, {
          'rating': avg,
          'ratingSum': clamped,
          'ratingsCount': newCount,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      });
    } on FirebaseException {
      rethrow;
    } catch (e) {
      throw Exception('Failed to submit rating: $e');
    }
  }

  Future<double?> getUserRating(String mosqueId, String userId) async {
    try {
      final doc = await _mosques.doc(mosqueId).collection('ratings').doc(userId).get();
      return doc.exists ? (doc.data()?['rating'] as num?)?.toDouble() : null;
    } catch (_) {
      return null;
    }
  }

  Future<void> verifyMosque(String mosqueId, String userId) async {
    try {
      final mosqueRef = _mosques.doc(mosqueId);
      final verifyRef = mosqueRef.collection('verifications').doc(userId);
      await firestore.runTransaction((tx) async {
        final mosqueSnap = await tx.get(mosqueRef);
        if (!mosqueSnap.exists || mosqueSnap.data() == null) {
          throw Exception('Mosque not found');
        }
        if ((await tx.get(verifyRef)).exists) return;
        final oldCount = (mosqueSnap.data()!['verificationCount'] as num?)?.toInt() ?? 0;
        tx.set(verifyRef, {'userId': userId, 'verifiedAt': FieldValue.serverTimestamp()});
        tx.update(mosqueRef, {
          'verificationCount': oldCount + 1,
          'lastVerifiedAt': FieldValue.serverTimestamp(),
        });
      });
    } on FirebaseException {
      rethrow;
    } catch (e) {
      throw Exception('Failed to verify mosque: $e');
    }
  }

  Future<bool> hasUserVerified(String mosqueId, String userId) async {
    try {
      final doc = await _mosques.doc(mosqueId).collection('verifications').doc(userId).get();
      return doc.exists;
    } catch (_) {
      return false;
    }
  }
}
