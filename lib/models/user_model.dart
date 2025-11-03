import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  final String uid;
  final String email;
  final String? name;
  final String? phone;
  final String rol;
  final String horario;


  AppUser({
    required this.uid,
    required this.email,
    this.name,
    this.phone,
    this.rol = 'masajista',
    this.horario = 'Semanal',
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'nombre': name,
      'telefono': phone,
      'rolID': rol,
      'horario': horario,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  factory AppUser.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AppUser(
      uid: doc.id,
      email: data['email'] ?? '',
      name: data['nombre'],
      phone: data['telefono'],
    );
  }
}
