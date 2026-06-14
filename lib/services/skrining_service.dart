import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SkriningService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> simpanHasil({
    required String parameter,
    required dynamic hasil,
    required String kategori,
    required String satuan,
    required String nilaiNormal,
  }) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    await _firestore.collection("hasil_skrining").add({
      "uid": uid,
      "parameter": parameter,
      "hasil": hasil,
      "kategori": kategori,
      "satuan": satuan,
      "nilaiNormal": nilaiNormal,
      "tanggal": Timestamp.now(),
    });
  }
}
