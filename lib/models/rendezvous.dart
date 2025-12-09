import 'medecin.dart';

class Rendezvous {
  final String id;
  final String patientId;
  final String medecinId;
  final DateTime date;
  final String status;
  final String notes;
  final Medecin? medecin; // <-- Ajouter ça

  Rendezvous({
    required this.id,
    required this.patientId,
    required this.medecinId,
    required this.date,
    required this.status,
    required this.notes,
    this.medecin,
  });

  factory Rendezvous.fromJson(Map<String, dynamic> json) {
    return Rendezvous(
      id: json['id'],
      patientId: json['patientId'],
      medecinId: json['medecinId'],
      date: DateTime.parse(json['date']),
      status: json['status'],
      notes: json['notes'] ?? "",
      medecin: json['medecin'] != null
          ? Medecin.fromJson(json['medecin'])
          : null, // <-- Parse l'objet medecin
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'patientId': patientId,
      'medecinId': medecinId,
      'date': date.toIso8601String(),
      'status': status,
      'notes': notes,
      'medecin': medecin?.toJson(), // <-- serialize si présent
    };
  }
}
