// lib/screens/patient/patient_consultations_screen.dart
import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../models/consultation.dart';
// import 'package:intl/intl.dart'; // Supprimé car le modèle ne contient pas de champ 'date'

class PatientConsultationsScreen extends StatefulWidget {
  final String patientId;

  const PatientConsultationsScreen({
    Key? key,
    required this.patientId,
  }) : super(key: key);

  @override
  State<PatientConsultationsScreen> createState() =>
      _PatientConsultationsScreenState();
}

class _PatientConsultationsScreenState
    extends State<PatientConsultationsScreen> {
  List<Consultation> _consultations = [];
  bool _isLoading = true;

  final Color primaryColor = const Color(0xFF2196F3);
  final Color secondaryColor = const Color(0xFF00BCD4);
  final Color accentColor = const Color(0xFFFF9800);

  @override
  void initState() {
    super.initState();
    _loadConsultations();
  }

  Future<void> _loadConsultations() async {
    setState(() => _isLoading = true);

    try {
      final consultations =
          await ApiService.getConsultationsByPatient(widget.patientId);

      if (consultations != null && mounted) {
        setState(() {
          _consultations = consultations;
          // Tri par date : supprimé car le modèle 'Consultation' n'a pas de champ 'date'.
          // Si vous avez un champ de date/heure, vous devrez l'ajouter au modèle.
          // _consultations.sort((a, b) => b.date.compareTo(a.date));
          _isLoading = false;
        });
      } else {
        if (mounted) {
          setState(() {
            _consultations = [];
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      print("Erreur chargement consultations: $e");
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
          "Mes Consultations",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: primaryColor))
          : _consultations.isEmpty
              ? _buildEmptyState()
              : RefreshIndicator(
                  onRefresh: _loadConsultations,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _consultations.length,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _buildConsultationCard(_consultations[index]),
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
            Icons.medical_information_outlined,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            "Aucune consultation",
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Vos consultations apparaîtront ici",
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConsultationCard(Consultation consultation) {
    // Suppression de l'affichage de la date/heure car le champ n'existe pas dans le modèle
    // final formattedDate = DateFormat('dd MMM yyyy', 'fr_FR').format(consultation.date);
    // final formattedTime = DateFormat('HH:mm').format(consultation.date);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _showConsultationDetails(consultation),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // En-tête avec médecin et date/heure
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.medical_services,
                      color: primaryColor,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          consultation.medecin?.nomComplet ?? "Médecin inconnu",
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF424242),
                          ),
                        ),
                        const SizedBox(height: 4),
                        // Suppression de l'affichage de la date/heure
                        // Row(
                        //   children: [
                        //     Icon(Icons.calendar_today,
                        //         size: 14, color: Colors.grey[600]),
                        //     const SizedBox(width: 4),
                        //     Text(
                        //       formattedDate,
                        //       style: TextStyle(
                        //         fontSize: 14,
                        //         color: Colors.grey[600],
                        //       ),
                        //     ),
                        //     const SizedBox(width: 12),
                        //     Icon(Icons.access_time,
                        //         size: 14, color: Colors.grey[600]),
                        //     const SizedBox(width: 4),
                        //     Text(
                        //       formattedTime,
                        //       style: TextStyle(
                        //         fontSize: 14,
                        //         color: Colors.grey[600],
                        //       ),
                        //     ),
                        //   ],
                        // ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    color: Colors.grey[400],
                    size: 28,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 12),

              // Motif
              _buildInfoRow(
                Icons.description_outlined,
                "Motif",
                consultation.motif,
                Colors.blue,
              ),
              const SizedBox(height: 8),

              // Diagnostic
              _buildInfoRow(
                Icons.assignment_outlined,
                "Diagnostic",
                consultation.diagnostic,
                Colors.green,
              ),

              // Traitement (si présent)
              if (consultation.traitement.isNotEmpty) ...[
                const SizedBox(height: 8),
                _buildInfoRow(
                  Icons.medication_outlined,
                  "Traitement",
                  consultation.traitement,
                  Colors.orange,
                ),
              ],

              // Signes vitaux (si présents)
              if (consultation.vitalSigns.bloodPressure.isNotEmpty ||
                  consultation.vitalSigns.heartRate > 0 ||
                  consultation.vitalSigns.bloodSugar > 0) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.favorite_border,
                              size: 16, color: Colors.red),
                          const SizedBox(width: 6),
                          const Text(
                            "Signes vitaux",
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF424242),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 12,
                        runSpacing: 8,
                        children: [
                          if (consultation.vitalSigns.bloodPressure.isNotEmpty)
                            _buildVitalSignChip(
                              "TA: ${consultation.vitalSigns.bloodPressure}",
                              Colors.red,
                            ),
                          if (consultation.vitalSigns.heartRate > 0)
                            _buildVitalSignChip(
                              "FC: ${consultation.vitalSigns.heartRate} bpm",
                              Colors.pink,
                            ),
                          // Correction : 'bloodSugar' au lieu de 'temperature'
                          if (consultation.vitalSigns.bloodSugar > 0)
                            _buildVitalSignChip(
                              "Glycémie: ${consultation.vitalSigns.bloodSugar}",
                              Colors.orange,
                            ),
                          // Suppression des autres signes vitaux non présents
                          // if (consultation.vitalSigns!.weight != null) ...
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value, Color color) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFF424242),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildVitalSignChip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  void _showConsultationDetails(Consultation consultation) {
    // Suppression de la date/heure
    // final formattedDate = DateFormat('dd MMMM yyyy', 'fr_FR').format(consultation.date);
    // final formattedTime = DateFormat('HH:mm').format(consultation.date);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) => SingleChildScrollView(
          controller: scrollController,
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                "Détails de la consultation",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),

              _buildDetailRow(
                Icons.medical_services,
                "Médecin",
                "Dr. ${consultation.medecinId}",
              ),
              // Suppression de la date et de l'heure
              // _buildDetailRow(
              //   Icons.calendar_today,
              //   "Date",
              //   formattedDate,
              // ),
              // _buildDetailRow(
              //   Icons.access_time,
              //   "Heure",
              //   formattedTime,
              // ),
              const Divider(height: 30),
              _buildDetailRow(
                Icons.description_outlined,
                "Motif de consultation",
                consultation.motif,
              ),
              _buildDetailRow(
                Icons.assignment_outlined,
                "Diagnostic",
                consultation.diagnostic,
              ),
              if (consultation.traitement.isNotEmpty)
                _buildDetailRow(
                  Icons.medication_outlined,
                  "Traitement prescrit",
                  consultation.traitement,
                ),

              // Signes vitaux détaillés
              if (consultation.vitalSigns.bloodPressure.isNotEmpty ||
                  consultation.vitalSigns.heartRate > 0 ||
                  consultation.vitalSigns.bloodSugar > 0) ...[
                const Divider(height: 30),
                const Text(
                  "Signes vitaux",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF424242),
                  ),
                ),
                const SizedBox(height: 15),
                if (consultation.vitalSigns.bloodPressure.isNotEmpty)
                  _buildDetailRow(
                    Icons.favorite,
                    "Tension artérielle",
                    consultation.vitalSigns.bloodPressure,
                  ),
                if (consultation.vitalSigns.heartRate > 0)
                  _buildDetailRow(
                    Icons.monitor_heart,
                    "Fréquence cardiaque",
                    "${consultation.vitalSigns.heartRate} bpm",
                  ),
                // Correction : 'bloodSugar' au lieu des autres
                if (consultation.vitalSigns.bloodSugar > 0)
                  _buildDetailRow(
                    Icons.bloodtype, // Icône appropriée
                    "Glycémie (Taux de sucre)",
                    "${consultation.vitalSigns.bloodSugar}",
                  ),
                // Suppression des autres signes vitaux non présents
                // if (consultation.vitalSigns!.temperature != null) ...
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: primaryColor),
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
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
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