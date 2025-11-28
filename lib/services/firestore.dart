import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  // GET COLLECTION OF NOTE
  final CollectionReference notes = FirebaseFirestore.instance.collection(
    'notes',
  );

  // CREATE: ADD A NEW NOTE
  Future<void> addNote(String note) {
    return notes.add({'note': note, 'timestamp': Timestamp.now()});
  }

  // READ: GET NOTE FROM DATABASE
  Stream<QuerySnapshot> getNotesStream() {
    final notesStream = notes
        .orderBy('timestamp', descending: true)
        .snapshots();
    return notesStream;
  }

  // UPDATE: UPDATE NOTES GIVEN A DOC ID
  Future<void> updateNote(String docID, String newNote) {
    return notes.doc(docID).update({
      'note': newNote,
      'timestamp': Timestamp.now(),
    });
  }

  // DELETE: DELETE NOTE GIVEN A DOC ID
  Future<void> deleteNote(String docID) {
    return notes.doc(docID).delete();
  }
}
