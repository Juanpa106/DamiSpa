import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:table_calendar/table_calendar.dart';
import '../services/firestore_service.dart';
import '../models/reservation.dart';
import '../theme/app_theme.dart';
import 'reservation_detail_screen.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  final _firestore = FirestoreService();
  final _user = FirebaseAuth.instance.currentUser!;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  Map<DateTime, List<Reservation>> _events = {};

  @override
  void initState() {
    super.initState();
    _loadReservations();
  }

  void _loadReservations() {
    _firestore.streamTodayReservations(_user.uid).listen((reservas) {
      setState(() {
        _events = {};
        for (var r in reservas) {
          final day = DateTime(r.fecha.year, r.fecha.month, r.fecha.day);
          if (_events[day] == null) _events[day] = [];
          _events[day]!.add(r);
        }
      });
    });
  }

  List<Reservation> _getEventsForDay(DateTime day) {
    return _events[DateTime(day.year, day.month, day.day)] ?? [];
  }

  @override
  Widget build(BuildContext context) {
    final selectedEvents = _getEventsForDay(_selectedDay ?? _focusedDay);

    return Scaffold(
      backgroundColor: const Color(0xFFFDF9FB),
      body: SafeArea(
        child: Container(
          decoration: const BoxDecoration(
            gradient: AppTheme.mainGradient,
          ),
          child: Column(
            children: [
              //  Encabezado superior
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back,
                          color: Colors.white, size: 28),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Text(
                      "Calendario",
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    AppTheme.spaIcon(size: 60),
                  ],
                ),
              ),

              // 🔹 Contenedor blanco inferior
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                  ),
                  child: Column(
                    children: [
                      // 📅 TableCalendar
                      TableCalendar<Reservation>(
                        locale: 'es_ES',
                        firstDay: DateTime.utc(2020, 1, 1),
                        lastDay: DateTime.utc(2030, 12, 31),
                        focusedDay: _focusedDay,
                        selectedDayPredicate: (day) =>
                            isSameDay(_selectedDay, day),
                        eventLoader: _getEventsForDay,
                        startingDayOfWeek: StartingDayOfWeek.monday,
                        calendarFormat: CalendarFormat.month,
                        onDaySelected: (selectedDay, focusedDay) {
                          setState(() {
                            _selectedDay = selectedDay;
                            _focusedDay = focusedDay;
                          });
                        },
                        headerStyle: const HeaderStyle(
                          titleCentered: true,
                          formatButtonVisible: false,
                          titleTextStyle: TextStyle(
                            color: AppTheme.blueDeep,
                            fontWeight: FontWeight.w700,
                            fontSize: 18,
                          ),
                        ),
                        calendarStyle: CalendarStyle(
                          todayDecoration: BoxDecoration(
                            color: AppTheme.pinkSoft.withOpacity(0.8),
                            shape: BoxShape.circle,
                          ),
                          selectedDecoration: const BoxDecoration(
                            color: AppTheme.blueDeep,
                            shape: BoxShape.circle,
                          ),
                          markerDecoration: const BoxDecoration(
                            color: AppTheme.pinkBright,
                            shape: BoxShape.circle,
                          ),
                          weekendTextStyle:
                              const TextStyle(color: AppTheme.blueDeep),
                        ),
                      ),

                      const SizedBox(height: 10),
                      const Divider(),

                      // 🔹 Lista de reservas del día
                      Expanded(
                        child: selectedEvents.isEmpty
                            ? const Center(
                                child: Text(
                                  "No hay reservas para este día 🕓",
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontSize: 16,
                                  ),
                                ),
                              )
                            : ListView.builder(
                                itemCount: selectedEvents.length,
                                itemBuilder: (context, i) {
                                  final r = selectedEvents[i];
                                  final hora =
                                      TimeOfDay.fromDateTime(r.fecha);
                                  return Container(
                                    margin:
                                        const EdgeInsets.symmetric(vertical: 6),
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
                                      leading: Container(
                                        width: 46,
                                        height: 46,
                                        decoration: BoxDecoration(
                                          color: AppTheme.pinkBright
                                              .withOpacity(0.8),
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: const Icon(Icons.spa,
                                            color: Colors.white, size: 26),
                                      ),
                                      title: Text(
                                        r.tipoMasaje,
                                        style: const TextStyle(
                                          color: AppTheme.blueDeep,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 16,
                                        ),
                                      ),
                                      subtitle: Text(
                                        "${r.clienteNombre} • ${hora.format(context)}",
                                        style: TextStyle(
                                          color: Colors.grey[700],
                                          fontSize: 14,
                                        ),
                                      ),
                                      trailing: Icon(
                                        Icons.circle,
                                        size: 14,
                                        color: r.estado == 'completada'
                                            ? Colors.green
                                            : (r.estado == 'cancelada'
                                                ? Colors.red
                                                : Colors.orange),
                                      ),
                                      onTap: () => Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              ReservationDetailScreen(
                                                  reserva: r),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
