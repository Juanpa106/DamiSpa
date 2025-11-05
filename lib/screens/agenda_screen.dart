import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/firestore_service.dart';
import '../models/reservation.dart';
import '../theme/app_theme.dart';
import 'reservation_detail_screen.dart';
import 'package:intl/intl.dart';

class AgendaScreen extends StatelessWidget {
  const AgendaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser!;
    final firestore = FirestoreService();

    return Scaffold(
      backgroundColor: const Color(0xFFFDF9FB),
      body: SafeArea(
        child: Container(
          decoration: const BoxDecoration(
            gradient: AppTheme.mainGradient,
          ),
          child: Column(
            children: [
              // Header superior con BackButton
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Botón atrás
                    IconButton(
                      icon: const Icon(Icons.arrow_back,
                          color: Colors.white, size: 28),
                      onPressed: () => Navigator.pop(context),
                    ),

                    const Text(
                      "Mi Agenda",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),

              // 🔹 Contenedor blanco inferior con las reservas
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                  ),
                  child: StreamBuilder<List<Reservation>>(
                    stream: firestore.streamTodayReservations(user.uid),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(
                          child: CircularProgressIndicator(
                              color: AppTheme.pinkBright),
                        );
                      }

                      if (snapshot.hasData) {
                        print("Documentos recibidos desde Firestore:");
                        for (var doc in (snapshot.data as List)) {
                          print(doc);
                        }
                      } else {
                        print("No llegaron documentos desde Firestore");
                      }


                      final reservas = snapshot.data ?? [];

                      if (reservas.isEmpty) {
                        return const Center(
                          child: Text(
                            "No hay reservas registradas",
                            style: TextStyle(color: Colors.grey, fontSize: 16),
                          ),
                        );
                      }

                      return ListView.builder(
                        itemCount: reservas.length,
                        itemBuilder: (context, i) {
                          final r = reservas[i];
                          final fechaLocal = r.fecha.subtract(const Duration(hours: 3));
                          final fechaStr = DateFormat('dd/MM/yyyy').format(fechaLocal);
                          final horaStr = DateFormat.jm().format(fechaLocal);
                         

                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              color: Colors.white,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.grey.withOpacity(0.15),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 10),
                              leading: Container(
                                width: 46,
                                height: 46,
                                decoration: BoxDecoration(
                                  color: AppTheme.pinkSoft.withOpacity(0.9),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(Icons.spa,
                                    color: Colors.white, size: 26),
                              ),
                              title: Text(
                                "${r.tipoMasaje} - ${r.clienteNombre}",
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16,
                                  color: AppTheme.blueDeep,
                                ),
                              ),
                              subtitle: Text(
                                "$fechaStr • $horaStr",
                                style: TextStyle(color: Colors.grey[700]),
                              ),
                              trailing: _estadoChip(r.estado),
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      ReservationDetailScreen(reserva: r),
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 🔸 Chip visual de estado
  Widget _estadoChip(String estado) {
    Color color;
    String texto;
    switch (estado) {
      case "completada":
        color = Colors.green;
        texto = "Completada";
        break;
      case "cancelada":
        color = Colors.red;
        texto = "Cancelada";
        break;
      default:
        color = Colors.orange;
        texto = "Pendiente";
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        border: Border.all(color: color.withOpacity(0.3)),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        texto,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }
}
