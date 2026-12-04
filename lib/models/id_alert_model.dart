import 'package:cloud_firestore/cloud_firestore.dart';

//////////////////////////////////////////IDENTIFICATION ALERT MODEL//////////////////////////////////////////
class IdAlert {

  final String id;
  final String catId;
  final String candidate;

  final String? weightCat;
  final String? bleCat;
  final String? cameraCat;

  final String? weightMatch;
  final String imagePath;

  final double? weight;
  final DateTime timestamp;

  final bool automatic;
  final bool visitLogged;
  final String status;

  const IdAlert({
    required this.id,
    required this.catId,
    required this.candidate,
    required this.weightCat,
    required this.bleCat,
    required this.cameraCat,
    required this.weightMatch,
    required this.imagePath,
    required this.weight,
    required this.timestamp,
    required this.automatic,
    required this.visitLogged,
    required this.status,
  });


  //////////////////////////////////////////IDENTIFICATION RESULTS//////////////////////////////////////////
  bool get hasSuggestedCat =>
      catId.trim().isNotEmpty;

  bool get weightConfirmed =>
      hasSuggestedCat && weightCat == candidate;

  bool get bleConfirmed =>
      hasSuggestedCat && bleCat == candidate;

  bool get cameraConfirmed =>
      hasSuggestedCat && cameraCat == candidate;


  //////////////////////////////////////////FROM FIRESTORE//////////////////////////////////////////
  factory IdAlert.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {

    final data = doc.data()!;

    return IdAlert(
      id: doc.id,

      catId: data['cat_id'] as String? ?? '',
      candidate: data['candidate'] as String? ?? 'Unknown cat',

      weightCat: data['weight_cat'] as String?,
      bleCat: data['ble_cat'] as String?,
      cameraCat: data['camera_cat'] as String?,

      weightMatch: data['weight_match'] as String?,
      imagePath: data['image_path'] as String? ?? '',

      weight: (data['weight'] as num?)?.toDouble(),
      
      timestamp:
          (data['timestamp'] as Timestamp).toDate(),

      automatic: data['automatic'] as bool,
      visitLogged: data['visit_logged'] as bool,
      status: data['status'] as String? ?? '',
    );
  }
}