// lib/models/rendezvous.dart

class Rendezvous {
  final String id;
  final String patientId;
  final String medecinId;
  final DateTime date;
  final String status;
  final String notes;

  Rendezvous({
    required this.id,
    required this.patientId,
    required this.medecinId,
    required this.date,
    this.status = "PENDING",
    this.notes = "",
  });

  factory Rendezvous.fromJson(Map<String, dynamic> json) {
    return Rendezvous(
      id: json['id'],
      patientId: json['patientId'],
      medecinId: json['medecinId'],
      date: DateTime.parse(json['date']),
      status: json['status'] ?? "PENDING",
      notes: json['notes'] ?? "",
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
    };
  }
}
