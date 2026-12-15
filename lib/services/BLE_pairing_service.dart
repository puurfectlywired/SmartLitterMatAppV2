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
    const names = {'okja': 'Okja', 'kujza': 'Kujza', 'zeusu': 'Zeusu', 'symposium test': 'Symposium Test'};
    final expected = names[catName.trim().toLowerCase()];
    if (expected == null) {
      throw ArgumentError('The prototype recognizes Okja, Kujza, Zeusu and Symposium Test only.');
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

