import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';


//////////////////////////////////////////POWER SERVICE//////////////////////////////////////////
class PowerService {

  static final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;


  //////////////////////////////////////////CURRENT USER//////////////////////////////////////////
  static User get _currentUser {

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('User is not logged in.');
    }

    return user;
  }


  //////////////////////////////////////////POWER REQUEST COLLECTION//////////////////////////////////////////
  static CollectionReference<Map<String, dynamic>>
      get _requestsCollection {

    return _firestore
        .collection('users')
        .doc(_currentUser.uid)
        .collection('commands')
        .doc('power')
        .collection('requests');
  }


  //////////////////////////////////////////REQUEST SHUTDOWN//////////////////////////////////////////
  static Future<String> requestShutdown() async {

    // CREATE REQUEST WITH AUTOMATIC DOCUMENT ID
    final requestRef = _requestsCollection.doc();

    // REQUIRE AN ACTIVE FIRESTORE CONNECTION
    await _firestore.runTransaction((transaction) async {

      // VERIFY CONNECTION TO FIRESTORE
      await transaction.get(requestRef);

      // CREATE SHUTDOWN REQUEST
      transaction.set(requestRef, {
        'command': 'shutdown',
        'status': 'pending',
        'created_at': FieldValue.serverTimestamp(),
      });
    });

    return requestRef.id;
  }


  //////////////////////////////////////////WATCH SHUTDOWN STATUS//////////////////////////////////////////
  static Stream<String> watchShutdownStatus(
    String requestId,
  ) {

    return _requestsCollection
        .doc(requestId)
        .snapshots(includeMetadataChanges: true)
        .where((snapshot) =>
            !snapshot.metadata.isFromCache &&
            !snapshot.metadata.hasPendingWrites)
        .map((snapshot) {

          if (!snapshot.exists) {
            throw Exception('Shutdown request no longer exists.');
          }

          return snapshot.data()?['status'] as String?
              ?? 'unknown';
        });
  }

}