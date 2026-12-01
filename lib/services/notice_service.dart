import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/constants.dart';
import '../models/notice.dart';

class NoticeService {
  final _col =
      FirebaseFirestore.instance.collection(AppConstants.noticesCollection);

  Stream<List<Notice>> streamNotices() {
    return _col
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map(Notice.fromDoc).toList());
  }

  Future<void> addNotice(Notice n) => _col.add(n.toMap());

  Future<void> updateNotice(Notice n) => _col.doc(n.id).update(n.toUpdateMap());

  Future<void> deleteNotice(String id) => _col.doc(id).delete();
}