import 'package:demi_spa/screens/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firestore_service.dart';
import '../models/reservation.dart';
import '../theme/app_theme.dart';
import '../services/auth_service.dart';
import 'agenda_screen.dart';
import 'calendar_screen.dart';
import 'profile_screen.dart';
import 'history_screen.dart';
import 'help_screen.dart';
import 'package:intl/intl.dart';

class HomeScreen extends StatefulWidget {
  final User user;
  const HomeScreen({super.key, required this.user});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _nombre = "";
  final firestore = FirestoreService();

  @override
  void initState() {
    super.initState();
    _loadUserName();
  }

  Future<void> _loadUserName() async {
    final doc = await FirebaseFirestore.instance
        .collection('usuarios')
        .doc(widget.user.uid)
        .get();

    if (doc.exists && doc.data()!.containsKey('nombre')) {
      setState(() => _nombre = doc['nombre']);
    } else {
      setState(() => _nombre = widget.user.email ?? "Masajista");
    }
  }

  @override
  Widget build(BuildContext context) {
    final userId = widget.user.uid;

    return Scaffold(
  
      //Drawer del lado izquierdo
      drawer: Drawer(
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            topRight: Radius.circular(30),
            bottomRight: Radius.circular(30),
          ),
        ),
        child: Container(
          decoration: const BoxDecoration(
            gradient: AppTheme.mainGradient,
          ),
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Encabezado del Drawer
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        radius: 30,
                        backgroundColor: Colors.white24,
                        child: Icon(Icons.person, color: Colors.white, size: 35),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _nombre.isNotEmpty ? _nombre : "Masajista",
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(color: Colors.white54, thickness: 1),
                

                // Opciones del menú
                _drawerItem(
                  icon: Icons.person_outline,
                  label: "Perfil",
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ProfileScreen()),
                    );
                  },
                ),
                _drawerItem(
                  icon: Icons.help_outline,
                  label: "Ayuda",
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const HelpScreen()),
                    );
                  },
                ),
                const Spacer(),
                const Divider(color: Colors.white54),
                _drawerItem(
                  icon: Icons.logout,
                  label: "Cerrar sesión",
                  onTap: () async {
                    await AuthService().signOut();
                    Navigator.pop(context);
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                    );
                  },
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ),
        
      // 🔹 Cuerpo principal
      body: SafeArea(
        child: Container(
          decoration: const BoxDecoration(
            gradient: AppTheme.mainGradient,
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // 🔸 Barra superior con ícono para abrir el Drawer
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Builder(
                      builder: (context) => IconButton(
                        icon: const Icon(Icons.menu,
                            color: Colors.white, size: 32),
                        onPressed: () => Scaffold.of(context).openDrawer(),
                      ),
                    ),
                    AppTheme.spaIcon(size: 60),
                  ],
                ),

                const SizedBox(height: 20),

                // 🔹 Texto de bienvenida
                Align(
                  alignment: Alignment.centerLeft,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Bienvenido,",
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.white.withOpacity(0.9),
                        ),
                      ),
                      Text(
                        _nombre.isNotEmpty ? _nombre : "Masajista",
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                // 🔹 Accesos rápidos
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _quickButton(
                      context,
                      icon: Icons.event_note,
                      label: "Agenda",
                      color: const Color.fromARGB(255, 169, 80, 129),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const AgendaScreen()),
                      ),
                    ),
                    _quickButton(
                      context,
                      icon: Icons.calendar_month,
                      label: "Calendario",
                      color: const Color.fromARGB(255, 152, 56, 161),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const CalendarScreen()),
                      ),
                    ),
                    _quickButton(
                      context,
                      icon: Icons.history,
                      label: "Historial",
                      color: const Color.fromARGB(255, 59, 40, 129),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const HistoryScreen()),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 30),

                // 🔹 Contenedor blanco con reservas del día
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
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 10,
                          offset: Offset(0, -3),
                        ),
                      ],
                    ),
                    child: StreamBuilder<List<Reservation>>(
                      stream: firestore.streamTodayReservations(userId),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                              child: CircularProgressIndicator(
                                  color: AppTheme.pinkBright));       
                        }

                        final reservas = snapshot.data ?? [];

                        if (reservas.isEmpty) {
                          return Center(
                            child: Text(
                              "No tienes reservas para hoy",
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 16,
                              ),
                            ),
                          );
                        }

                        return ListView.builder(
                          itemCount: reservas.length,
                          itemBuilder: (context, i) {
                            final r = reservas[i];
                            final fechaLocal = r.fecha.subtract(const Duration(hours: 3));
                            final horaStr = DateFormat.jm().format(fechaLocal);
                            return Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppTheme.whiteTransparent,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: AppTheme.pinkBright.withOpacity(0.3),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 48,
                                    height: 48,
                                    decoration: BoxDecoration(
                                      color: AppTheme.pinkBright.withOpacity(0.8),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(Icons.spa,
                                        color: Colors.white, size: 26),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          r.tipoMasaje,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                            color: AppTheme.blueDeep,
                                          ),
                                        ),
                                        Text(
                                          "${r.clienteNombre} • ${horaStr}",
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: Colors.grey[700],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Icon(
                                    Icons.circle,
                                    color: r.estado == 'completada'
                                        ? Colors.green
                                        : r.estado == 'cancelada'
                                            ? Colors.red
                                        : r.estado == 'pendiente'
                                            ? Colors.orange
                                            : AppTheme.pinkBright,
                                    size: 14,
                                  ),
                                ],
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
      ),
    );


  }

  // 🔸 Botón rápido reutilizable
  Widget _quickButton(BuildContext context,
      {required IconData icon,
      required String label,
      required Color color,
      required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.4),
                  blurRadius: 6,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(icon, color: Colors.white, size: 28),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  // 🔸 Ítem de menú del Drawer
  Widget _drawerItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.white),
      title: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 16,
        ),
      ),
      onTap: onTap,
    );
  }
}
