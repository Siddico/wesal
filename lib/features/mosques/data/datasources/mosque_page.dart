import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:wassal/features/mosques/data/models/mosque_model.dart';

class MosquePage {
  final List<MosqueModel> mosques;
  final DocumentSnapshot<Map<String, dynamic>>? lastDocument;
  final bool hasMore;

  const MosquePage({
    required this.mosques,
    this.lastDocument,
    required this.hasMore,
  });
}
