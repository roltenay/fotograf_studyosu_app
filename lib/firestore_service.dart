import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // 1. YAPILAN HER İŞLEMDE LOG KAYDI TUTMA
  Future<void> saveLog(String userId, String action) async {
    await _db.collection('logs').add({
      'userId': userId,
      'action': action,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  // 2. REZERVASYON EKLEME (Müşteri)
  Future<void> createAppointment({
    required String userId,
    required String customerEmail,
    required String date,
    required String time,
    required String packageType,
  }) async {
    DocumentReference docRef = await _db.collection('appointments').add({
      'customerId': userId,
      'customerEmail': customerEmail,
      'dateTime': "$date $time",
      'packageType': packageType,
      'status': 'Beklemede',
      'selectedPrint': 'Secilmedi',
      'createdAt': FieldValue.serverTimestamp(),
    });

    await saveLog(userId, "Musteri yeni bir rezervasyon olusturdu. ID: ${docRef.id}");
  }

  // 3. BASKI SEÇİMİ GÜNCELLEME (Müşteri)
  Future<void> updatePrintSelection(String docId, String userId, String printStyle) async {
    await _db.collection('appointments').doc(docId).update({
      'selectedPrint': printStyle,
    });
    await saveLog(userId, "Rezervasyon ($docId) icin baski secimi yapildi: $printStyle");
  }

  // 4. REZERVASYON DURUMU GÜNCELLEME (Admin)
  Future<void> updateAppointmentStatus(String docId, String adminId, String newStatus) async {
    await _db.collection('appointments').doc(docId).update({
      'status': newStatus,
    });
    await saveLog(adminId, "Admin rezervasyon durumunu guncelledi: $newStatus (ID: $docId)");
  }
}