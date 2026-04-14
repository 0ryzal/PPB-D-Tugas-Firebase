import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Ambil notes milik user yang sedang login saja
  CollectionReference<Map<String, dynamic>> _notesOf(String uid) =>
      _db.collection('users').doc(uid).collection('notes');

  String get _uid {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      throw StateError('User belum login. Silakan login ulang.');
    }
    return uid;
  }

  // CREATE
  Future<void> addNote({
    required String title,
    required String content,
    required DateTime tgl,
    required String label,
  }) {
    return _notesOf(_uid).add({
      'title': title,
      'content': content,
      'tgl': Timestamp.fromDate(tgl),
      'label': label,
      'createdAt': Timestamp.now(),
    });
  }

  // READ – realtime stream
  Stream<QuerySnapshot<Map<String, dynamic>>> getNotes() {
    return _notesOf(_uid).snapshots();
  }

  // UPDATE
  Future<void> updateNote({
    required String id,
    required String title,
    required String content,
    required DateTime tgl,
    required String label,
  }) {
    return _notesOf(_uid).doc(id).update({
      'title': title,
      'content': content,
      'tgl': Timestamp.fromDate(tgl),
      'label': label,
      'createdAt': Timestamp.now(),
    });
  }

  Future<void> updateNoteByReference({
    required DocumentReference<Map<String, dynamic>> reference,
    required String title,
    required String content,
    required DateTime tgl,
    required String label,
  }) {
    return reference.update({
      'title': title,
      'content': content,
      'tgl': Timestamp.fromDate(tgl),
      'label': label,
      'createdAt': Timestamp.now(),
    });
  }

  // DELETE
  Future<void> deleteNote(String id) {
    return _notesOf(_uid).doc(id).delete();
  }

  Future<void> deleteNoteByReference(
    DocumentReference<Map<String, dynamic>> reference,
  ) {
    return reference.delete();
  }
}
