import 'package:cloud_firestore/cloud_firestore.dart';

class MosqueLiveStats {
  final int checkinCount;
  final bool hasCheckedIn;
  final Map<String, int> crowdCounts;
  final String? myCrowdLevel;

  const MosqueLiveStats({
    required this.checkinCount,
    required this.hasCheckedIn,
    required this.crowdCounts,
    required this.myCrowdLevel,
  });
}

class MosqueLiveService {
  final FirebaseFirestore firestore;
  final String mosqueId;
  final String todayKey;

  MosqueLiveService({
    required this.firestore,
    required this.mosqueId,
    required this.todayKey,
  });

  DocumentReference<Map<String, dynamic>> get _mosqueRef =>
      firestore.collection('mosques').doc(mosqueId);

  Future<MosqueLiveStats> fetch(String? uid) async {
    final twoHoursAgo =
        Timestamp.fromDate(DateTime.now().subtract(const Duration(hours: 2)));
    final results = await Future.wait([
      _mosqueRef.collection('checkins').where('dayKey', isEqualTo: todayKey).count().get(),
      if (uid != null)
        _mosqueRef.collection('checkins').doc(uid).get()
      else
        Future<DocumentSnapshot<Map<String, dynamic>>?>.value(null),
      _mosqueRef
          .collection('crowd')
          .where('updatedAt', isGreaterThanOrEqualTo: twoHoursAgo)
          .limit(80)
          .get(),
    ]);

    final countAgg = results[0] as AggregateQuerySnapshot;
    final myCheckin = results[1] as DocumentSnapshot<Map<String, dynamic>>?;
    final crowdSnap = results[2] as QuerySnapshot<Map<String, dynamic>>;

    final counts = {'quiet': 0, 'moderate': 0, 'crowded': 0};
    String? myVote;
    for (final d in crowdSnap.docs) {
      final lvl = d.data()['level'] as String?;
      if (lvl != null && counts.containsKey(lvl)) counts[lvl] = counts[lvl]! + 1;
      if (uid != null && d.id == uid) myVote = lvl;
    }

    return MosqueLiveStats(
      checkinCount: countAgg.count ?? 0,
      hasCheckedIn: myCheckin?.data()?['dayKey'] == todayKey,
      crowdCounts: counts,
      myCrowdLevel: myVote,
    );
  }

  Future<void> setCheckin(String uid, bool checkedIn) {
    final ref = _mosqueRef.collection('checkins').doc(uid);
    return checkedIn
        ? ref.set({'userId': uid, 'dayKey': todayKey, 'createdAt': FieldValue.serverTimestamp()})
        : ref.delete();
  }

  Future<void> voteCrowd(String uid, String level) {
    return _mosqueRef.collection('crowd').doc(uid).set({
      'userId': uid,
      'level': level,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
