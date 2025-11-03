import 'package:flutter/material.dart';
import '../models/reservation.dart';
import '../services/firestore_service.dart';
import 'package:intl/intl.dart';

class ReservationDetailScreen extends StatelessWidget {
  final Reservation reserva;
  const ReservationDetailScreen({super.key, required this.reserva});

  @override
  Widget build(BuildContext context) {
    final firestore = FirestoreService();
    final fechaLocal = reserva.fecha.subtract(const Duration(hours: 3));
    final fechaStr = DateFormat('dd/MM/yyyy').format(fechaLocal);
    final horaStr = DateFormat('HH:mm').format(fechaLocal);

    return Scaffold(
      appBar: AppBar(title: const Text("Detalle de Reserva")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Cliente: ${reserva.clienteNombre}",
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text("Tipo de masaje: ${reserva.tipoMasaje}",
                style: const TextStyle(fontSize: 18)),
            Text("Fecha: ${DateFormat('dd/MM/yyyy').format(fechaLocal)}",
                style: const TextStyle(fontSize: 16)),
            Text("Hora: ${DateFormat.jm().format(fechaLocal)}",
                style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 20),
            Text("Estado actual: ${reserva.estado}",
                style: const TextStyle(fontSize: 16, color: Colors.grey)),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  icon: const Icon(Icons.check_circle_outline),
                  label: const Text("Completada"),
                  style:
                      ElevatedButton.styleFrom(backgroundColor: Colors.green),
                  onPressed: () async {
                    await firestore.updateReservationStatus(
                        reserva.id!, 'completada');
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Reserva completada ✅")));
                  },
                ),
                ElevatedButton.icon(
                  icon: const Icon(Icons.cancel_outlined),
                  label: const Text("Cancelar"),
                  style:
                      ElevatedButton.styleFrom(backgroundColor: Colors.red),
                  onPressed: () async {
                    await firestore.updateReservationStatus(
                        reserva.id!, 'cancelada');
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Reserva cancelada ❌")));
                  },
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
