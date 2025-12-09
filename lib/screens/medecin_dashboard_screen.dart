// lib/screens/medecin_dashboard_screen.dart
import 'package:flutter/material.dart';

class MedecinDashboardScreen extends StatelessWidget {
  const MedecinDashboardScreen({Key? key, required userData}) : super(key: key);

  // Couleurs
  final Color primaryColor = Colors.blueAccent;
  final Color accentColor = Colors.orangeAccent;
  final Color backgroundColor = Colors.white;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Dashboard Médecin"),
        backgroundColor: primaryColor,
      ),
      backgroundColor: backgroundColor,
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Bienvenue Médecin !",
              style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: primaryColor),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                // Ici tu peux naviguer vers la liste des patients, consultations, etc.
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: accentColor,
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text("Voir mes patients"),
            ),
            const SizedBox(height: 15),
            ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: accentColor,
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text("Mes rendez-vous"),
            ),
            const SizedBox(height: 15),
            ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: accentColor,
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text("Mes consultations"),
            ),
          ],
        ),
      ),
    );
  }
}
