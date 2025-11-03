import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/reservation.dart';
import '../models/user_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;


  Stream<List<Reservation>> streamAllReservations(String uid) {
    return _db
      .collection('reservas')
      .where('masajistaID', isEqualTo: uid)
      .snapshots()
      .map((snap) =>
          snap.docs.map((d) => Reservation.fromDoc(d)).toList());
    }

    Stream<List<Reservation>> streamTodayReservations(String uid) {
    return streamAllReservations(uid).map((reservas) {
      final now = DateTime.now();
      return reservas.where((r) =>
          r.fecha.year == now.year &&
          r.fecha.month == now.month &&
          r.fecha.day == now.day &&
          r.estado != "cancelada" // opcional
      ).toList();
    });
  }


  // Cambiar estado de una reserva
  Future<void> updateReservationStatus(String id, String estado) {
    return _db.collection('reservas').doc(id).update({'estado': estado});
  }

  // --- Perfil de usuario ---
  Future<void> saveUser(AppUser user) async {
    await _db.collection('usuarios').doc(user.uid).set(user.toMap(), SetOptions(merge: true));
  }

  Stream<AppUser?> streamUserProfile(String uid) {
    return _db.collection('usuarios').doc(uid).snapshots().map((doc) {
      if (!doc.exists) return null;
      return AppUser.fromDoc(doc);
    });
  }

  
}
