import 'package:cloud_firestore/cloud_firestore.dart';

class Reservation {
  final String id;
  final String masajistaID;
  final String clienteNombre;
  final String tipoMasaje;
  final DateTime fecha;
  final String estado;

  Reservation({
    required this.id,
    required this.masajistaID,
    required this.clienteNombre,
    required this.tipoMasaje,
    required this.fecha,
    required this.estado,
  });

  factory Reservation.fromDoc(DocumentSnapshot doc) {
  final data = doc.data() as Map<String, dynamic>;

  
  DateTime fecha;
  if (data['fecha'] is Timestamp) {
    fecha = (data['fecha'] as Timestamp).toDate();
  } else if (data['fecha'] is String) {
    fecha = DateTime.tryParse(data['fecha']) ?? DateTime.now();
  } else {
    fecha = DateTime.now();
  }

  return Reservation(
    id: doc.id,
    masajistaID: data['masajistaID'] ?? '',
    clienteNombre: data['nombre'] ?? 'Cliente',
    tipoMasaje: (data['servicio'] as String?)?.split(" — ").first ?? 'Sin tipo',
    fecha: fecha,
    estado: data['estado']?.toString() ?? 'pendiente',
  );
  }
}


