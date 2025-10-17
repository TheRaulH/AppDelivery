import 'package:cloud_firestore/cloud_firestore.dart';
class UbicacionModel {
  final String uid; // repartidor
  final double lat;
  final double lng;
  final DateTime timestamp;

  UbicacionModel({
    required this.uid,
    required this.lat,
    required this.lng,
    required this.timestamp,
  });

  factory UbicacionModel.fromMap(Map<String, dynamic> map) => UbicacionModel(
    uid: map['uid'],
    lat: (map['lat'] as num).toDouble(),
    lng: (map['lng'] as num).toDouble(),
    timestamp: (map['timestamp'] as Timestamp).toDate(),
  );

  Map<String, dynamic> toMap() => {
    'uid': uid,
    'lat': lat,
    'lng': lng,
    'timestamp': timestamp,
  };
}
