import 'package:cloud_firestore/cloud_firestore.dart';

class Reservation {
  String? id;
  final String uidMasajista;    
  final String clienteNombre;
  final String tipoMasaje;
  final DateTime fecha;
  final String estado;

  Reservation({
    this.id,
    required this.uidMasajista,
    required this.clienteNombre,
    required this.tipoMasaje,
    required this.fecha,
    this.estado = 'pendiente',
  });

  Map<String, dynamic> toMap() {
    return {
      'uid_masajista': uidMasajista,   
      'cliente_nombre': clienteNombre,
      'tipo_masaje': tipoMasaje,
      'fecha': Timestamp.fromDate(fecha),
      'estado': estado,
    };
  }

  factory Reservation.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Reservation(
      id: doc.id,
      uidMasajista: data['uid_masajista'],  
      clienteNombre: data['cliente_nombre'],
      tipoMasaje: data['tipo_masaje'],
      fecha: (data['fecha'] as Timestamp).toDate(),
      estado: data['estado'] ?? 'pendiente',
    );
  }
}
