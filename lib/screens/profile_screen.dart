import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _auth = FirebaseAuth.instance;
  final _formKey = GlobalKey<FormState>();
  final _phoneCtrl = TextEditingController();
  final List<String> _tiposMasaje = [
    "Descontracturante",
    "Relajante",
    "Ambos"
  ];

  String _nombre = "";
  String _email = "";
  String _rol = "";
  String _tipoSeleccionado = "Ambos";
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final uid = _auth.currentUser!.uid;
    final doc =
        await FirebaseFirestore.instance.collection('usuarios').doc(uid).get();

    if (doc.exists) {
      final data = doc.data()!;
      setState(() {
        _nombre = data['nombre'] ?? '';
        _email = data['email'] ?? '';
        _rol = data['rol'] ?? 'Masajista';
        _phoneCtrl.text = data['telefono'] ?? '';
        _tipoSeleccionado = data['tipoMasajes']?[0] ?? 'Ambos';
        _isLoading = false;
      });
    }
  }

  Future<void> _saveProfile() async {
    final uid = _auth.currentUser!.uid;

    await FirebaseFirestore.instance.collection('usuarios').doc(uid).update({
      'telefono': _phoneCtrl.text.trim(),
      'tipoMasajes': [_tipoSeleccionado],
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text("Perfil actualizado correctamente ✅"),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: AppTheme.pinkBright)),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFFDF9FB),
      body: SafeArea(
        child: Container(
          decoration: const BoxDecoration(
            gradient: AppTheme.mainGradient,
          ),
          child: Column(
            children: [
              //  Encabezado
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
                      "Mi Perfil",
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

              // 🔹 Contenedor blanco con datos del perfil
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
                  child: Form(
                    key: _formKey,
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(
                            child: CircleAvatar(
                              radius: 50,
                              backgroundColor: AppTheme.pinkBright,
                              child: const Icon(Icons.person,
                                  color: Colors.white, size: 50),
                            ),
                          ),
                          const SizedBox(height: 20),

                          Center(
                            child: Text(
                              _nombre,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.blueDeep,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Center(
                            child: Text(
                              _rol,
                              style: const TextStyle(
                                fontSize: 16,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                          const Divider(height: 40),

                          // 📧 Email (solo lectura)
                          const Text(
                            "Correo electrónico",
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 5),
                          TextFormField(
                            readOnly: true,
                            initialValue: _email,
                            decoration: const InputDecoration(
                              prefixIcon: Icon(Icons.email_outlined),
                            ),
                          ),
                          const SizedBox(height: 20),

                          // ☎️ Teléfono
                          const Text(
                            "Teléfono",
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 5),
                          TextFormField(
                            controller: _phoneCtrl,
                            keyboardType: TextInputType.phone,
                            decoration: const InputDecoration(
                              prefixIcon: Icon(Icons.phone),
                              hintText: "Ej: +56 9 1234 5678",
                            ),
                          ),
                          const SizedBox(height: 20),

                          // 💆‍♀️ Tipo de masaje
                          const Text(
                            "Tipo de masajes que realiza",
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 5),
                          DropdownButtonFormField<String>(
                            initialValue: _tipoSeleccionado,
                            items: _tiposMasaje
                                .map((tipo) => DropdownMenuItem(
                                      value: tipo,
                                      child: Text(tipo),
                                    ))
                                .toList(),
                            onChanged: (v) =>
                                setState(() => _tipoSeleccionado = v!),
                            decoration: const InputDecoration(
                              prefixIcon: Icon(Icons.spa_outlined),
                            ),
                          ),

                          const SizedBox(height: 30),

                          // 💾 Botón guardar
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              icon: const Icon(Icons.save),
                              label: const Text("Guardar cambios"),
                              onPressed: _saveProfile,
                            ),
                          ),
                        ],
                      ),
                    ),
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
