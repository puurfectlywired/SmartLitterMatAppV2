
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/weight_alert_model.dart';
import '../models/weight_measurement_model.dart';

import '../other/firebase_id_formatter.dart';

//////////////////////////////////////////WEIGHT ALERT SERVICE//////////////////////////////////////////
class WeightAlertService {

  static final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  // WEIGHTS ARE STORED IN POUNDS
  static const double weightThresholdPercent = 5.0;

  // ROLLING AVERAGE SETTINGS
  static const int comparisonDays = 7;
  static const int minimumDaysPerWindow = 3;


  //////////////////////////////////////////CURRENT USER//////////////////////////////////////////
  static User get _currentUser {

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('User is not logged in.');
    }

    return user;
  }


  //////////////////////////////////////////CAT DOCUMENT//////////////////////////////////////////
  static DocumentReference<Map<String, dynamic>>
      _catDocument(String catId) {

    return _firestore
        .collection('users')
        .doc(_currentUser.uid)
        .collection('cats')
        .doc(catId);
  }


  //////////////////////////////////////////WEIGHT MEASUREMENTS//////////////////////////////////////////
  static CollectionReference<Map<String, dynamic>>
      _weightCollection(String catId) {

    return _catDocument(catId)
        .collection('weight_measurements');
  }


  //////////////////////////////////////////ACTIVE WEIGHT ALERTS//////////////////////////////////////////
  static CollectionReference<Map<String, dynamic>>
      _alertsCollection(String catId) {

    return _catDocument(catId)
        .collection('weight_alerts');
  }


  //////////////////////////////////////////WEIGHT ALERT HISTORY//////////////////////////////////////////
  static CollectionReference<Map<String, dynamic>>
      _historyCollection(String catId) {

    return _catDocument(catId)
        .collection('weight_alert_history');
  }

  //////////////////////////////////////////CALCULATE DAILY WEIGHT AVERAGES//////////////////////////////////////////
  static Map<DateTime, double> _calculateDailyAverages(
    List<WeightMeasurement> measurements,
  ) {

    final Map<DateTime, List<double>> dailyWeights = {};

    // GROUP WEIGHT MEASUREMENTS BY CALENDAR DAY
    for (final measurement in measurements) {

      // IGNORE INVALID WEIGHT MEASUREMENTS
      if (!measurement.weight.isFinite ||
          measurement.weight <= 0) {
        continue;
      }

      final local = measurement.timestamp.toLocal();

      final day = DateTime(
        local.year,
        local.month,
        local.day,
      );

      dailyWeights
          .putIfAbsent(day, () => <double>[])
          .add(measurement.weight);
    }

    final Map<DateTime, double> dailyAverages = {};

    // CALCULATE AVERAGE WEIGHT FOR EACH DAY
    for (final entry in dailyWeights.entries) {

      final totalWeight = entry.value.fold<double>(
        0.0,
        (sum, weight) => sum + weight,
      );

      dailyAverages[entry.key] =
          totalWeight / entry.value.length;
    }

    return dailyAverages;
  }

  //////////////////////////////////////////CALCULATE ROLLING WEIGHT AVERAGE//////////////////////////////////////////
  static double? _calculateRollingAverage({
    required Map<DateTime, double> dailyAverages,
    required DateTime startDate,
    required DateTime endDate,
  }) {

    final List<double> weights = [];

    // GET DAILY AVERAGES WITHIN THE DATE RANGE
    for (final entry in dailyAverages.entries) {

      final date = entry.key;

      if (!date.isBefore(startDate) &&
          !date.isAfter(endDate)) {

        weights.add(entry.value);
      }
    }

    // REQUIRE SUFFICIENT DATA
    if (weights.length < minimumDaysPerWindow) {
      return null;
    }

    // CALCULATE AVERAGE WEIGHT
    final totalWeight = weights.fold<double>(
      0.0,
      (sum, weight) => sum + weight,
    );

    return totalWeight / weights.length;
  }

  //////////////////////////////////////////CHECK WEIGHT HISTORY//////////////////////////////////////////
  static Future<void> checkWeightHistory(String catId) async {

    // GET ALL WEIGHT MEASUREMENTS
    final snapshot = await _weightCollection(catId)
        .orderBy('timestamp')
        .get();

    if (snapshot.docs.isEmpty) {
      return;
    }

    final measurements = snapshot.docs
        .map(WeightMeasurement.fromFirestore)
        .toList();

    // CALCULATE DAILY WEIGHT AVERAGES
    final dailyAverages =
        _calculateDailyAverages(measurements);

    // REQUIRE SUFFICIENT MEASURED DAYS
    if (dailyAverages.length < minimumDaysPerWindow * 2) {
      return;
    }

    // SORT MEASUREMENT DATES CHRONOLOGICALLY
    final dates = dailyAverages.keys.toList()
      ..sort();

    final firstDate = dates.first;
    final lastDate = dates.last;

    // FIRST POSSIBLE 14-DAY COMPARISON
    DateTime currentDate = DateTime(
      firstDate.year,
      firstDate.month,
      firstDate.day + (comparisonDays * 2) - 1,
    );

    // TRACK THE PREVIOUS ALERT DIRECTION
    String? previousAlertType;

    // CHECK EACH CALENDAR DAY
    while (!currentDate.isAfter(lastDate)) {

      // MOST RECENT SEVEN-DAY WINDOW
      final currentStartDate = DateTime(
        currentDate.year,
        currentDate.month,
        currentDate.day - comparisonDays + 1,
      );

      // PREVIOUS SEVEN-DAY WINDOW
      final previousEndDate = DateTime(
        currentStartDate.year,
        currentStartDate.month,
        currentStartDate.day - 1,
      );

      final previousStartDate = DateTime(
        previousEndDate.year,
        previousEndDate.month,
        previousEndDate.day - comparisonDays + 1,
      );

      // CALCULATE PREVIOUS SEVEN-DAY AVERAGE
      final previousAverage = _calculateRollingAverage(
        dailyAverages: dailyAverages,
        startDate: previousStartDate,
        endDate: previousEndDate,
      );

      // CALCULATE CURRENT SEVEN-DAY AVERAGE
      final currentAverage = _calculateRollingAverage(
        dailyAverages: dailyAverages,
        startDate: currentStartDate,
        endDate: currentDate,
      );

      // CHECK THAT BOTH WINDOWS HAVE SUFFICIENT DATA
      if (previousAverage != null &&
          currentAverage != null) {

        // CALCULATE CHANGE BETWEEN WEEKLY AVERAGES
        final weightChange =
            currentAverage - previousAverage;

        // CALCULATE PERCENTAGE WEIGHT CHANGE
        final percentChange =
            (weightChange / previousAverage) * 100;

        // DETERMINE ALERT TYPE
        String? alertType;

        if (percentChange >= weightThresholdPercent - 0.000001) {

          alertType = 'gain';

        } else if (
          percentChange <= -weightThresholdPercent + 0.000001
        ) {

          alertType = 'loss';
        }

        // RESET WHEN WEIGHT CHANGE RETURNS BELOW THRESHOLD
        if (alertType == null) {

          previousAlertType = null;

        } else if (alertType != previousAlertType) {

          // AVOID REPEATING THE SAME CONTINUOUS TREND
          previousAlertType = alertType;

          // GENERATE ALERT DOCUMENT ID
          final alertId = FirebaseIdFormatter.weightAlert(
            type: alertType,
            timestamp: currentDate,
          );

          // CREATE WEIGHT ALERT
          await _createWeightAlert(
            catId: catId,
            alertId: alertId,
            type: alertType,
            previousWeight: previousAverage,
            currentWeight: currentAverage,
            weightChange: weightChange,
            timestamp: currentDate,
          );
        }
      }

      // MOVE BOTH WINDOWS FORWARD BY ONE CALENDAR DAY
      currentDate = DateTime(
        currentDate.year,
        currentDate.month,
        currentDate.day + 1,
      );
    }
  }


  //////////////////////////////////////////CREATE WEIGHT ALERT//////////////////////////////////////////
  static Future<void> _createWeightAlert({
    required String catId,
    required String alertId,
    required String type,
    required double previousWeight,
    required double currentWeight,
    required double weightChange,
    required DateTime timestamp,
  }) async {

    final alertRef = _alertsCollection(catId).doc(alertId);

    // CHECK IF ALERT HAS ALREADY BEEN ACKNOWLEDGED
    final historySnapshot = await _historyCollection(catId)
        .where('sourceAlertId', isEqualTo: alertId)
        .limit(1)
        .get();

    if (historySnapshot.docs.isNotEmpty) {
      return;
    }

    // CREATE ALERT ONLY IF IT DOES NOT ALREADY EXIST
    await _firestore.runTransaction((transaction) async {

      final activeSnapshot =
          await transaction.get(alertRef);

      if (activeSnapshot.exists) {
        return;
      }

      final alert = WeightAlert(
        id: alertId,
        catId: catId,
        type: type,
        previousWeight: previousWeight,
        currentWeight: currentWeight,
        weightChange: weightChange,
        timestamp: timestamp,
        status: 'active',
      );

      transaction.set(
        alertRef,
        alert.toFirestore(),
      );
    });
  }


  //////////////////////////////////////////GET ACTIVE WEIGHT ALERTS//////////////////////////////////////////
  static Future<List<WeightAlert>> getAlerts(
    String catId,
  ) async {

    final snapshot = await _alertsCollection(catId)
        .orderBy('timestamp', descending: true)
        .get();

    return snapshot.docs
        .map(WeightAlert.fromFirestore)
        .toList();
  }


  //////////////////////////////////////////WATCH ACTIVE WEIGHT ALERTS//////////////////////////////////////////
  static Stream<List<WeightAlert>> watchAlerts(
    String catId,
  ) {

    return _alertsCollection(catId)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {

      return snapshot.docs
          .map(WeightAlert.fromFirestore)
          .toList();
    });
  }


  //////////////////////////////////////////ACKNOWLEDGE WEIGHT ALERT//////////////////////////////////////////
  static Future<void> acknowledgeAlert({
    required String catId,
    required String alertId,
  }) async {

    final alertRef =
        _alertsCollection(catId).doc(alertId);

    final acknowledgedAt = DateTime.now();

    // MOVE ALERT TO HISTORY IN ONE TRANSACTION
    await _firestore.runTransaction((transaction) async {

      final alertSnapshot =
          await transaction.get(alertRef);

      // ALREADY ACKNOWLEDGED
      if (!alertSnapshot.exists) {
        return;
      }

      final alertData = alertSnapshot.data()!;

      // GENERATE HISTORY DOCUMENT ID
      final historyId =
          FirebaseIdFormatter.weightAlertHistory(
        type: alertData['type'] as String,
        acknowledgedAt: acknowledgedAt,
      );

      final historyRef =
          _historyCollection(catId).doc(historyId);

      // PREVENT OVERWRITING EXISTING HISTORY
      final historySnapshot =
          await transaction.get(historyRef);

      if (historySnapshot.exists) {
        throw Exception(
          'Weight alert history ID already exists.',
        );
      }

      // MOVE ALERT TO HISTORY
      transaction.set(historyRef, {
        ...alertData,
        'sourceAlertId': alertId,
        'status': 'acknowledged',
        'acknowledgedAt': Timestamp.fromDate(acknowledgedAt),
      });

      transaction.delete(alertRef);
    });
  }


  //////////////////////////////////////////GET WEIGHT ALERT HISTORY//////////////////////////////////////////
  static Future<List<WeightAlert>> getAlertHistory(
    String catId,
  ) async {

    final snapshot = await _historyCollection(catId)
        .orderBy('timestamp', descending: true)
        .get();

    return snapshot.docs
        .map(WeightAlert.fromFirestore)
        .toList();
  }


  //////////////////////////////////////////WATCH WEIGHT ALERT HISTORY//////////////////////////////////////////
  static Stream<List<WeightAlert>> watchAlertHistory(
    String catId,
  ) {

    return _historyCollection(catId)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {

      return snapshot.docs
          .map(WeightAlert.fromFirestore)
          .toList();
    });
  }
}
