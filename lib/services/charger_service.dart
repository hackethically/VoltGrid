import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../models/charger.dart';

class ChargerService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instanceFor(
    app: Firebase.app(),
    databaseId: 'ojasgore',
  );

  Stream<QuerySnapshot<Map<String, dynamic>>> getChargers() {
    return _firestore.collection('chargers').snapshots();
  }

  Stream<DocumentSnapshot<Map<String, dynamic>>> getChargerStatus(
    String chargerId,
  ) {
    return _firestore
        .collection('chargers')
        .doc(chargerId)
        .snapshots();
  }
}