import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ayuda'),
        backgroundColor: const Color.fromARGB(255, 103, 81, 184),
      ),
      body: SafeArea(
        child: Container(
          decoration: const BoxDecoration(gradient: AppTheme.mainGradient),
          child: Container(
            margin: const EdgeInsets.only(top: 16),
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: ListView(
              children: [
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  icon: const Icon(Icons.email_outlined),
                  label: const Text("Contactar soporte"),
                  onPressed: () {
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _faqTile(String q, String a) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(q,
              style: const TextStyle(
                  fontWeight: FontWeight.bold, color: AppTheme.blueDeep)),
          const SizedBox(height: 6),
          Text(a, style: const TextStyle(color: Colors.black87)),
        ],
      ),
    );
  }
}
