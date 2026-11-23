
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/foundation.dart';

// //////////////////////////////////////////BLE PAIRING SERVICE//////////////////////////////////////////
// class BlePairingService {

//   static final FirebaseFirestore _firestore =
//       FirebaseFirestore.instance;

//   static const String deviceId = 'mat001';

//   // CURRENT FIREBASE USER
//   static User get _currentUser {
//     final user = FirebaseAuth.instance.currentUser;

//     if (user == null) {
//       throw Exception('User is not logged in.');
//     }

//     return user;
//   }

//   // GENERATE UNIQUE REQUEST ID
//   static String _newRequestId() {
//     return _firestore
//         .collection('status')
//         .doc()
//         .id;
//   }


//   // SEND SCAN COMMAND TO RASPBERRY PI
//   static Future<String> requestScan({
//     required String catId,
//     required String catName,
//     required String deviceId,
//   }) async {

//     final user = FirebaseAuth.instance.currentUser;

//     if (user == null) {
//       throw Exception('User is not logged in.');
//     }

//     final requestId = _firestore
//         .collection('status')
//         .doc()
//         .id;

//     await _firestore
//         .collection('status')
//         .doc(deviceId)
//         .update({
//           'command': 'scan',
//           'request_id': requestId,
//           'status': 'pending',
//           'cat_id': catId,
//         });

//     debugPrint('BLE SCAN REQUEST SENT: $requestId');

//     return requestId;
//   }




//   // CONFIRM BEACON ASSIGNMENT ON RASPBERRY PI
//   static Future<String> requestPair({
//     required String catId,
//     required String catName,
//     required String deviceId,
//     required String tagId,
//   }) async {

//     final user = FirebaseAuth.instance.currentUser;

//     if (user == null) {
//       throw Exception('User is not logged in.');
//     }

//     final requestId = _firestore
//         .collection('status')
//         .doc()
//         .id;

//     await _firestore
//         .collection('status')
//         .doc(deviceId)
//         .update({
//           'command': 'confirm',
//           'request_id': requestId,
//           'status': 'pending',
//           'cat': catName.trim().toLowerCase(),
//           'cat_id': catId,
//         });

//     debugPrint('BLE CONFIRM REQUEST SENT: $requestId');

//     return requestId;
//   }




//   // CANCEL PAIRING
//   static Future<String> requestCancel({
//     required String deviceId,
//   }) async {

//     final requestId = _newRequestId();

//       await _firestore
//       .collection('status')
//       .doc(deviceId)
//       .update({
//         'command': 'cancel',
//         'request_id': requestId,
//         'status': 'pending',
//       });

//     return requestId;
//   }


//   // REQUEST EXISTING PI ASSIGNMENTS
//   static Future<String> requestList({
//     required String deviceId,
//   }) async {

//     // GENERATE UNIQUE REQUEST ID
//     final requestId = _newRequestId();

//     // SEND LIST COMMAND TO RASPBERRY PI
//     await _firestore
//         .collection('status')
//         .doc(deviceId)
//         .update({
//           'command': 'list',
//           'request_id': requestId,
//           'status': 'pending',
//         });

//     debugPrint('BLE LIST REQUEST SENT: $requestId');

//     return requestId;
//   }

//   // LISTEN FOR RESPONSE FROM RASPBERRY PI
//   static Stream<DocumentSnapshot<Map<String, dynamic>>>
//       watchRequest({
//     required String requestId,
//     required String deviceId,
//   }) {

//     return _firestore
//         .collection('status')
//         .doc(deviceId)
//         .snapshots()
//         .where((snapshot) =>
//             snapshot.data()?['request_id'] == requestId);
//   }

//   // SAVE CONFIRMED BEACON TO CAT PROFILE
//   static Future<void> savePairedTag({
//     required String catId,
//     required String deviceId,
//     required String tagId,
//   }) async {

//     final user = _currentUser;

//     await _firestore
//         .collection('users')
//         .doc(user.uid)
//         .collection('cats')
//         .doc(catId)
//         .update({
//           'ble_mac': tagId.toUpperCase(),
//           'ble_device_id': deviceId,
//           'ble_status': 'paired',
//           'ble_paired_at': FieldValue.serverTimestamp(),
//         });

//     debugPrint('BLE TAG SAVED TO CAT PROFILE');
//   }


//   // UNPAIR BLE TAG FROM RASPBERRY PI AND CAT PROFILE
//   static Future<void> unpairTag({
//     required String catId,
//     required String catName,
//     required String deviceId,
//   }) async {

//     final user = _currentUser;

//     // FIRESTORE REFERENCES
//     final catRef = _firestore
//         .collection('users')
//         .doc(user.uid)
//         .collection('cats')
//         .doc(catId);

//     final commandRef = _firestore
//         .collection('status')
//         .doc(deviceId);

//     // GENERATE UNIQUE REQUEST ID
//     final requestId = _newRequestId();

//     // SEND UNPAIR COMMAND TO RASPBERRY PI
//     await commandRef.update({
//       'command': 'unpair',
//       'request_id': requestId,
//       'status': 'pending',
//       'cat': catName.trim().toLowerCase(),
//       'cat_id': catId,
//     });

//     debugPrint('BLE UNPAIR REQUEST SENT: $requestId');

//     // WAIT FOR RASPBERRY PI RESPONSE
//     final response = await watchRequest(
//       requestId: requestId,
//       deviceId: deviceId,
//     )
//         .firstWhere((snapshot) {
//           final status = snapshot.data()?['status'];

//           return status == 'unpaired' ||
//               status == 'failed';
//         })
//         .timeout(const Duration(seconds: 30));

//     final data = response.data();

//     if (data?['status'] != 'unpaired') {
//       throw Exception(
//         data?['response'] ?? 'BLE unpairing failed.',
//       );
//     }

//     debugPrint('BLE TAG UNPAIRED ON RASPBERRY PI');

//     // REMOVE BLE INFORMATION FROM CAT PROFILE
//     await catRef.update({
//       'ble_mac': FieldValue.delete(),
//       'ble_device_id': FieldValue.delete(),
//       'ble_status': 'unpaired',
//       'ble_paired_at': FieldValue.delete(),
//     });

//     debugPrint('BLE TAG REMOVED FROM CAT PROFILE');
//   }


// }


import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

/// Commands and responses for the single prototype mat.
/// The Raspberry Pi owns BLE assignments and writes the paired status
/// into each cat profile. The Flutter app only requests changes.
class BlePairingService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const String deviceId = 'mat001';

  static User get _currentUser {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw StateError('User is not logged in.');
    }
    return user;
  }

  /// The new mailbox that main.py polls every five seconds.
  static DocumentReference<Map<String, dynamic>> get _commandRef =>
      _firestore
          .collection('users')
          .doc(_currentUser.uid)
          .collection('commands')
          .doc('ble');

  static String _newRequestId() =>
      _firestore.collection('users').doc(_currentUser.uid)
          .collection('commands').doc().id;

  static void _checkDevice(String requestedDeviceId) {
    if (requestedDeviceId != deviceId) {
      throw ArgumentError('Only $deviceId is connected to this prototype.');
    }
  }

  /// The Pi currently supports only these name-based document IDs.
  /// Do not silently convert a lowercase Firestore *document ID*;
  /// that would target a different profile.
  static String _verifiedCatId(String catId, String catName) {
    const names = {'okja': 'Okja', 'kujza': 'Kujza', 'zeusu': 'Zeusu'};
    final expected = names[catName.trim().toLowerCase()];
    if (expected == null) {
      throw ArgumentError('The prototype recognizes Okja, Kujza and Zeusu only.');
    }
    if (catId != expected) {
      throw StateError(
        'The cat profile document ID is "$catId", but the Pi expects '
        '"$expected". Rename/migrate the Firestore document before pairing.',
      );
    }
    return expected;
  }

  static Future<String> _sendCommand(
    String command, {
    String? cat,
    String? catId,
    String? mac,
  }) async {
    final requestId = _newRequestId();
    final fields = <String, dynamic>{
      'command': command,
      'request_id': requestId,
      'status': 'pending',
      if (cat != null) 'cat': cat,
      if (catId != null) 'cat_id': catId,
      if (mac != null) 'mac': mac.toUpperCase(),
    };

    // One atomic write so the Pi never sees a partial command.
    // merge:true also allows the mailbox to be created if it doesn't exist.
    await _commandRef.set(fields, SetOptions(merge: true));
    debugPrint('BLE $command request sent: $requestId');
    return requestId;
  }

  static Future<String> requestScan({
    required String catId,
    required String catName,
    required String deviceId,
  }) async {
    _checkDevice(deviceId);
    final cat = _verifiedCatId(catId, catName);
    return _sendCommand('scan', catId: cat);
  }

  static Future<String> requestPair({
    required String catId,
    required String catName,
    required String deviceId,
    required String tagId,
  }) async {
    _checkDevice(deviceId);
    final cat = _verifiedCatId(catId, catName);
    // The Pi compares this MAC with the candidate from the recent scan.
    return _sendCommand(
      'confirm',
      cat: cat,
      catId: cat,
      mac: tagId,
    );
  }

  static Future<String> requestCancel({required String deviceId}) async {
    _checkDevice(deviceId);
    return _sendCommand('cancel');
  }

  static Future<String> requestList({required String deviceId}) async {
    _checkDevice(deviceId);
    return _sendCommand('list');
  }

  static Stream<DocumentSnapshot<Map<String, dynamic>>> watchRequest({
    required String requestId,
    required String deviceId,
  }) {
    _checkDevice(deviceId);
    return _commandRef.snapshots().where((snapshot) =>
        snapshot.data()?['request_id'] == requestId);
  }

  /// Retained because BLE_pairing.dart calls this after a successful response.
  /// Pairings are already saved to the profile by the Pi in a transaction:
  /// verify, rather than writing sensor-owned BLE data from the app.
  static Future<void> savePairedTag({
    required String catId,
    required String deviceId,
    required String tagId,
  }) async {
    _checkDevice(deviceId);
    final snapshot = await _firestore
        .collection('users')
        .doc(_currentUser.uid)
        .collection('cats')
        .doc(catId)
        .get();
    final profile = snapshot.data();
    if (!snapshot.exists ||
        profile?['ble_status'] != 'paired' ||
        profile?['ble_mac']?.toString().toUpperCase() != tagId.toUpperCase()) {
      throw StateError('The Pi has not saved this beacon to the cat profile.');
    }
    debugPrint('BLE pairing verified in cat profile.');
  }

  static Future<void> unpairTag({
    required String catId,
    required String catName,
    required String deviceId,
  }) async {
    _checkDevice(deviceId);
    final cat = _verifiedCatId(catId, catName);
    final requestId = await _sendCommand('unpair', cat: cat, catId: cat);

    final response = await watchRequest(
      requestId: requestId,
      deviceId: deviceId,
    ).firstWhere((snapshot) {
      final status = snapshot.data()?['status'];
      return status == 'unpaired' || status == 'failed';
    }).timeout(const Duration(seconds: 45));

    final data = response.data();
    if (data?['status'] != 'unpaired') {
      throw StateError(data?['response']?.toString() ?? 'BLE unpairing failed.');
    }
    // The Pi also removes ble_mac / ble_device_id / ble_paired_at.
    debugPrint('BLE tag unpaired by Raspberry Pi.');
  }
}

