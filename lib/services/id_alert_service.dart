import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

//models
import '../models/id_alert_model.dart';


//////////////////////////////////////////IDENTIFICATION ALERT SERVICE//////////////////////////////////////////
class IdAlertService {

  static final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  static final FirebaseStorage _storage =
      FirebaseStorage.instance;


  //////////////////////////////////////////CURRENT USER//////////////////////////////////////////
  static User get _currentUser {

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('User is not logged in.');
    }

    return user;
  }


  //////////////////////////////////////////USER DOCUMENT//////////////////////////////////////////
  static DocumentReference<Map<String, dynamic>>
      get _userDocument {

    return _firestore
        .collection('users')
        .doc(_currentUser.uid);
  }


  //////////////////////////////////////////IDENTIFICATION LOG COLLECTION//////////////////////////////////////////
  static CollectionReference<Map<String, dynamic>>
      get _IdCollection {

    return _userDocument
        .collection('identification_logs');
  }


  //////////////////////////////////////////WATCH IDENTIFICATION ALERTS//////////////////////////////////////////
  static Stream<List<IdAlert>>
      watchAlerts() {

    return _IdCollection
        .where('automatic', isEqualTo: false)
        .where('status', isEqualTo: 'pending')
        .where('visit_logged', isEqualTo: false)
        .snapshots()
        .map((snapshot) {

      final alerts = snapshot.docs
        .map(IdAlert.fromFirestore)
        .where((alert) => alert.catId.trim().isNotEmpty)
        .toList();

      // SORT NEWEST FIRST
      alerts.sort(
        (a, b) => b.timestamp.compareTo(a.timestamp),
      );

      return alerts;
    });
  }


  //////////////////////////////////////////GET IDENTIFICATION IMAGE//////////////////////////////////////////
  static Future<String> getImageUrl(
    String imagePath,
  ) async {

    final expectedPrefix =
        'users/${_currentUser.uid}/identification_images/';

    if (!imagePath.startsWith(expectedPrefix)) {
      throw Exception('Invalid identification image path.');
    }

    return await _storage
        .ref(imagePath)
        .getDownloadURL();
  }


  //////////////////////////////////////////CONFIRM CAT IDENTIFICATION//////////////////////////////////////////
  static Future<void> confirmId({
    required String logId,
    required String catId,
  }) async {

    final userRef = _userDocument;

    // ORIGINAL IDENTIFICATION LOG
    final logRef = userRef
        .collection('identification_logs')
        .doc(logId);

    // CONFIRMED CAT PROFILE
    final catRef = userRef
        .collection('cats')
        .doc(catId);

    // WEIGHT MEASUREMENT DOCUMENT
    final weightRef = catRef
        .collection('weight_measurements')
        .doc(logId);

    // LITTER VISIT DOCUMENT
    final visitRef = catRef
        .collection('litter_visits')
        .doc(logId);


    // TRANSFER VISIT DATA IN ONE TRANSACTION
    await _firestore.runTransaction((transaction) async {

      // RETRIEVE ORIGINAL IDENTIFICATION LOG
      final logSnapshot =
          await transaction.get(logRef);

      if (!logSnapshot.exists) {
        throw Exception(
          'This identification alert no longer exists.',
        );
      }

      final alert =
          IdAlert.fromFirestore(logSnapshot);


      // VERIFY VISIT REQUIRES CONFIRMATION
      if (alert.automatic ||
          alert.visitLogged ||
          alert.status != 'pending') {

        throw Exception(
          'This visit has already been processed.',
        );
      }


      // VERIFY SUGGESTED CAT
      if (alert.catId != catId) {
        throw Exception(
          'The selected cat does not match the suggested cat.',
        );
      }


      // VERIFY CAT PROFILE EXISTS
      final catSnapshot =
          await transaction.get(catRef);

      if (!catSnapshot.exists) {
        throw Exception(
          'The selected cat profile no longer exists.',
        );
      }


      // VERIFY WEIGHT IS VALID
      if (!alert.weight.isFinite || alert.weight <= 0) {
        throw Exception('Invalid weight measurement.');
      }


      // PREVENT DUPLICATE MEASUREMENTS AND VISITS
      final weightSnapshot =
          await transaction.get(weightRef);

      final visitSnapshot =
          await transaction.get(visitRef);

      if (weightSnapshot.exists || visitSnapshot.exists) {
        throw Exception(
          'Data associated with this visit already exists.',
        );
      }


      // USE ORIGINAL VISIT TIMESTAMP
      final timestamp =
          Timestamp.fromDate(alert.timestamp);


      // SAVE WEIGHT MEASUREMENT
      transaction.set(weightRef, {
        'weight': alert.weight,
        'timestamp': timestamp,
      });


      // SAVE LITTER VISIT
      transaction.set(visitRef, {
        'visit': true,
        'timestamp': timestamp,
      });


      // REMOVE CONFIRMED IDENTIFICATION ALERT
      transaction.delete(logRef);
    });
  }
}