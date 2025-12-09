// TODO Implement this library.
// lib/screens/patient/patient_dossier_screen.dart
import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../models/dossier_medical.dart';
import 'package:intl/intl.dart';

class PatientDossierScreen extends StatefulWidget {
  final String patientId;

  const PatientDossierScreen({
    Key? key,
    required this.patientId,
  }) : super(key: key);

  @override
  State<PatientDossierScreen> createState() => _PatientDossierScreenState();
}

class _PatientDossierScreenState extends State<PatientDossierScreen> {
  List<DossierMedical> _dossiers = [];
  bool _isLoading = true;

  final Color primaryColor = const Color(0xFF2196F3);
  final Color secondaryColor = const Color(0xFF00BCD4);
  final Color accentColor = const Color(0xFFFF9800);

  @override
  void initState() {
    super.initState();
    _loadDossiers();
  }

  Future<void> _loadDossiers() async {
    setState(() => _isLoading = true);

    try {
      final dossiers = await ApiService.getDossiersByPatient(widget.patientId);

      if (dossiers != null && mounted) {
        setState(() {
          _dossiers = dossiers;
          _isLoading = false;
        });
      } else {
        if (mounted) {
          setState(() {
            _dossiers = [];
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      print("Erreur chargement dossiers: $e");
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: primaryColor,
        title: const Text(
          "Dossier Médical",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: primaryColor))
          : _dossiers.isEmpty
              ? _buildEmptyState()
              : RefreshIndicator(
                  onRefresh: _loadDossiers,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _dossiers.length,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: _buildDossierCard(_dossiers[index]),
                      );
                    },
                  ),
                ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.folder_open,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            "Aucun dossier médical",
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Votre dossier sera créé par votre médecin",
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildDossierCard(DossierMedical dossier) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // En-tête
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.medical_information,
                    color: primaryColor,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 15),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Dossier Médical",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF424242),
                        ),
                      ),
                      Text(
                        "Informations médicales",
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 20),

            // Allergies
            _buildSection(
              icon: Icons.warning_amber_rounded,
              title: "Allergies",
              color: Colors.red,
              child: dossier.allergies.isEmpty
                  ? const Text(
                      "Aucune allergie connue",
                      style: TextStyle(color: Colors.grey),
                    )
                  : Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: dossier.allergies
                          .map((allergie) => _buildChip(
                                allergie,
                                Colors.red,
                              ))
                          .toList(),
                    ),
            ),
            const SizedBox(height: 20),

            // Médicaments
            _buildSection(
              icon: Icons.medication_outlined,
              title: "Médicaments",
              color: Colors.orange,
              child: dossier.medications.isEmpty
                  ? const Text(
                      "Aucun médicament",
                      style: TextStyle(color: Colors.grey),
                    )
                  : Column(
                      children: dossier.medications
                          .map((med) => _buildMedicationTile(med))
                          .toList(),
                    ),
            ),
            const SizedBox(height: 20),

            // Signes vitaux
            _buildSection(
              icon: Icons.favorite_border,
              title: "Signes Vitaux",
              color: Colors.pink,
              child: Column(
                children: [
                  _buildVitalSignRow(
                    "Tension artérielle",
                    dossier.vitalSigns.bloodPressure.isNotEmpty
                        ? dossier.vitalSigns.bloodPressure
                        : "Non renseigné",
                    Icons.favorite,
                    Colors.red,
                  ),
                  const SizedBox(height: 12),
                  _buildVitalSignRow(
                    "Fréquence cardiaque",
                    dossier.vitalSigns.heartRate > 0
                        ? "${dossier.vitalSigns.heartRate} bpm"
                        : "Non renseigné",
                    Icons.monitor_heart,
                    Colors.pink,
                  ),
                  const SizedBox(height: 12),
                  _buildVitalSignRow(
                    "Glycémie",
                    dossier.vitalSigns.bloodSugar > 0
                        ? "${dossier.vitalSigns.bloodSugar} mg/dL"
                        : "Non renseigné",
                    Icons.bloodtype,
                    Colors.purple,
                  ),
                ],
              ),
            ),

            // Notes du médecin
            if (dossier.doctorNotes.isNotEmpty) ...[
              const SizedBox(height: 20),
              _buildSection(
                icon: Icons.note_outlined,
                title: "Notes du Médecin",
                color: Colors.blue,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Colors.blue.withOpacity(0.2),
                    ),
                  ),
                  child: Text(
                    dossier.doctorNotes,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF424242),
                      height: 1.5,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSection({
    required IconData icon,
    required String title,
    required Color color,
    required Widget child,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        child,
      ],
    );
  }

  Widget _buildChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
      ),
    );
  }

  Widget _buildMedicationTile(Medication med) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Colors.orange.withOpacity(0.2),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.medication,
              color: Colors.orange,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  med.name,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF424242),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "${med.dose} • ${med.frequency}",
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVitalSignRow(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: color.withOpacity(0.2),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF424242),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}