import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/log_model.dart';
import '../services/firebase_service.dart';

class LogService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const String _collection = 'logs';

  static Stream<List<LogModel>> getLogsStream({String? userId}) {
    CollectionReference logsRef = _firestore.collection(_collection);

    Query query = logsRef.orderBy('timestamp', descending: true);

    // Use current authenticated user ID if none provided
    String currentUserId = userId ?? FirebaseService.userId ?? '';
    if (currentUserId.isNotEmpty) {
      query = query.where('userId', isEqualTo: currentUserId);
    }

    return query.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return LogModel.fromFirestore(
            doc.data() as Map<String, dynamic>, doc.id);
      }).toList();
    });
  }

  static Future<List<LogModel>> getLogs(
      {String? userId, int limit = 50}) async {
    CollectionReference logsRef = _firestore.collection(_collection);

    Query query = logsRef.orderBy('timestamp', descending: true).limit(limit);

    if (userId != null) {
      query = query.where('userId', isEqualTo: userId);
    }

    QuerySnapshot snapshot = await query.get();

    return snapshot.docs.map((doc) {
      return LogModel.fromFirestore(doc.data() as Map<String, dynamic>, doc.id);
    }).toList();
  }

  static Future<void> addLog(LogModel log) async {
    await _firestore.collection(_collection).doc(log.id).set(log.toFirestore());
  }

  static Future<void> updateLog(LogModel log) async {
    await _firestore
        .collection(_collection)
        .doc(log.id)
        .update(log.toFirestore());
  }

  static Future<void> deleteLog(String logId) async {
    await _firestore.collection(_collection).doc(logId).delete();
  }

  static Future<LogModel?> getLogById(String logId) async {
    DocumentSnapshot doc =
        await _firestore.collection(_collection).doc(logId).get();

    if (doc.exists) {
      return LogModel.fromFirestore(doc.data() as Map<String, dynamic>, doc.id);
    }

    return null;
  }
}
