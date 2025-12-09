// lib/screens/patient/patient_appointments_screen.dart
import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../models/rendezvous.dart';
import 'package:intl/intl.dart';

class PatientAppointmentsScreen extends StatefulWidget {
  final String patientId;

  const PatientAppointmentsScreen({
    Key? key,
    required this.patientId,
  }) : super(key: key);

  @override
  State<PatientAppointmentsScreen> createState() =>
      _PatientAppointmentsScreenState();
}

class _PatientAppointmentsScreenState
    extends State<PatientAppointmentsScreen> {
  List<Rendezvous> _appointments = [];
  List<Rendezvous> _filteredAppointments = [];
  bool _isLoading = true;
  String _selectedFilter = 'tous';

  final Color primaryColor = const Color(0xFF2196F3);
  final Color secondaryColor = const Color(0xFF00BCD4);
  final Color accentColor = const Color(0xFFFF9800);

  @override
  void initState() {
    super.initState();
    _loadAppointments();
  }

  Future<void> _loadAppointments() async {
    setState(() => _isLoading = true);

    try {
      final appointments =
          await ApiService.getRendezvousByPatient(widget.patientId);

      // ⚡ DEBUG - Ajoute ces prints pour voir ce que tu reçois
      if (appointments != null && appointments.isNotEmpty) {
        print("📥 Premier RDV reçu:");
        print("  - ID: ${appointments[0].id}");
        print("  - MedecinId: ${appointments[0].medecinId}");
        print("  - Medecin objet: ${appointments[0].medecin}");
        if (appointments[0].medecin != null) {
          print("  - Medecin nom: ${appointments[0].medecin!.nom}");
          print("  - Medecin prenom: ${appointments[0].medecin!.prenom}");
          print("  - Medecin nomComplet: ${appointments[0].medecin!.nomComplet}");
        }
      }

      if (appointments != null && mounted) {
        setState(() {
          _appointments = appointments;
          _filterAppointments();
          _isLoading = false;
        });
      } else {
        if (mounted) {
          setState(() {
            _appointments = [];
            _filteredAppointments = [];
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      print("❌ Erreur chargement rendez-vous: $e");
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _filterAppointments() {
    setState(() {
      if (_selectedFilter == 'tous') {
        _filteredAppointments = _appointments;
      } else {
        _filteredAppointments = _appointments
            .where((rdv) => rdv.status == _selectedFilter)
            .toList();
      }
      // Trier par date (plus récent en premier)
      _filteredAppointments.sort((a, b) => b.date.compareTo(a.date));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: Column(
        children: [
          // Filtres
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterChip('Tous', 'tous', _appointments.length),
                  const SizedBox(width: 8),
                  _buildFilterChip(
                    'En attente',
                    'en_attente',
                    _appointments
                        .where((r) => r.status == 'en_attente')
                        .length,
                  ),
                  const SizedBox(width: 8),
                  _buildFilterChip(
                    'Confirmé',
                    'confirme',
                    _appointments.where((r) => r.status == 'confirme').length,
                  ),
                  const SizedBox(width: 8),
                  _buildFilterChip(
                    'Annulé',
                    'annule',
                    _appointments.where((r) => r.status == 'annule').length,
                  ),
                  const SizedBox(width: 8),
                  _buildFilterChip(
                    'Terminé',
                    'termine',
                    _appointments.where((r) => r.status == 'termine').length,
                  ),
                ],
              ),
            ),
          ),

          // Liste des rendez-vous
          Expanded(
            child: _isLoading
                ? Center(
                    child: CircularProgressIndicator(color: primaryColor),
                  )
                : _filteredAppointments.isEmpty
                    ? _buildEmptyState()
                    : RefreshIndicator(
                        onRefresh: _loadAppointments,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _filteredAppointments.length,
                          itemBuilder: (context, index) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _buildAppointmentCard(
                                _filteredAppointments[index],
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String value, int count) {
    final isSelected = _selectedFilter == value;
    return FilterChip(
      label: Text('$label ($count)'),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _selectedFilter = value;
          _filterAppointments();
        });
      },
      backgroundColor: Colors.grey[200],
      selectedColor: primaryColor.withOpacity(0.2),
      labelStyle: TextStyle(
        color: isSelected ? primaryColor : Colors.black87,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
      checkmarkColor: primaryColor,
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.event_busy,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            _selectedFilter == 'tous'
                ? "Aucun rendez-vous"
                : "Aucun rendez-vous ${_getFilterLabel()}",
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Tirez pour actualiser",
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  String _getFilterLabel() {
    switch (_selectedFilter) {
      case 'en_attente':
        return 'en attente';
      case 'confirme':
        return 'confirmé';
      case 'annule':
        return 'annulé';
      case 'termine':
        return 'terminé';
      default:
        return '';
    }
  }

  Widget _buildAppointmentCard(Rendezvous rdv) {
    final statusColors = {
      'en_attente': Colors.orange,
      'confirme': Colors.green,
      'annule': Colors.red,
      'termine': Colors.grey,
    };

    final statusLabels = {
      'en_attente': 'En attente',
      'confirme': 'Confirmé',
      'annule': 'Annulé',
      'termine': 'Terminé',
    };

    final formattedDate = DateFormat('dd MMM yyyy', 'fr_FR').format(rdv.date);
    final formattedTime = DateFormat('HH:mm').format(rdv.date);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _showAppointmentDetails(rdv),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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
                        // ⚡ CORRECTION 1: Enlève le "Dr." car nomComplet le contient déjà
                        Text(
                          rdv.medecin?.nomComplet ?? "Médecin inconnu",
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF424242),
                          ),
                        ),
                        const SizedBox(height: 4),
                        // ⚡ AJOUT: Affiche la spécialité si disponible
                        if (rdv.medecin?.specialite != null && rdv.medecin!.specialite!.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Text(
                              rdv.medecin!.specialite!,
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey[600],
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ),
                        Row(
                          children: [
                            Icon(Icons.calendar_today,
                                size: 14, color: Colors.grey[600]),
                            const SizedBox(width: 4),
                            Text(
                              formattedDate,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[600],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Icon(Icons.access_time,
                                size: 14, color: Colors.grey[600]),
                            const SizedBox(width: 4),
                            Text(
                              formattedTime,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: statusColors[rdv.status]?.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      statusLabels[rdv.status] ?? rdv.status,
                      style: TextStyle(
                        color: statusColors[rdv.status],
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              if (rdv.notes.isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.note, size: 16, color: Colors.grey[600]),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          rdv.notes,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey[700],
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (rdv.status == 'en_attente') ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _cancelAppointment(rdv),
                        icon: const Icon(Icons.close, size: 18),
                        label: const Text("Annuler"),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          side: const BorderSide(color: Colors.red),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _showAppointmentDetails(Rendezvous rdv) {
    final formattedDate = DateFormat('dd MMMM yyyy', 'fr_FR').format(rdv.date);
    final formattedTime = DateFormat('HH:mm').format(rdv.date);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.9,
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
                "Détails du rendez-vous",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              // ⚡ CORRECTION 2: Utilise medecin?.nomComplet au lieu de medecinId
              _buildDetailRow(
                Icons.medical_services,
                "Médecin",
                rdv.medecin?.nomComplet ?? "Médecin inconnu",
              ),
              // ⚡ AJOUT: Affiche la spécialité
              if (rdv.medecin?.specialite != null && rdv.medecin!.specialite!.isNotEmpty)
                _buildDetailRow(
                  Icons.local_hospital,
                  "Spécialité",
                  rdv.medecin!.specialite!,
                ),
              // ⚡ AJOUT: Affiche le téléphone si disponible
              if (rdv.medecin?.telephone != null && rdv.medecin!.telephone!.isNotEmpty)
                _buildDetailRow(
                  Icons.phone,
                  "Téléphone",
                  rdv.medecin!.telephone!,
                ),
              _buildDetailRow(Icons.calendar_today, "Date", formattedDate),
              _buildDetailRow(Icons.access_time, "Heure", formattedTime),
              _buildDetailRow(
                Icons.info_outline,
                "Statut",
                _getStatusLabel(rdv.status),
              ),
              if (rdv.notes.isNotEmpty)
                _buildDetailRow(Icons.note, "Notes", rdv.notes),
              const SizedBox(height: 20),
              if (rdv.status == 'en_attente')
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      _cancelAppointment(rdv);
                    },
                    icon: const Icon(Icons.close),
                    label: const Text("Annuler le rendez-vous"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // ⚡ AJOUT: Helper pour formater le statut
  String _getStatusLabel(String status) {
    const statusLabels = {
      'en_attente': 'En attente',
      'confirme': 'Confirmé',
      'annule': 'Annulé',
      'termine': 'Terminé',
    };
    return statusLabels[status] ?? status;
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

  void _cancelAppointment(Rendezvous rdv) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text("Annuler le rendez-vous"),
        content: const Text(
          "Êtes-vous sûr de vouloir annuler ce rendez-vous ?",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Non"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            onPressed: () async {
              Navigator.pop(context);
              final success =
                  await ApiService.updateRendezvousStatus(rdv.id, 'annule');
              if (success && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Rendez-vous annulé avec succès"),
                    backgroundColor: Colors.green,
                  ),
                );
                _loadAppointments();
              } else if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Erreur lors de l'annulation"),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: const Text("Oui, annuler", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}