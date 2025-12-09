// lib/models/consultation.dart

class VitalSigns {
  final String bloodPressure;
  final int heartRate;
  final int bloodSugar;

  VitalSigns({
    this.bloodPressure = "",
    this.heartRate = 0,
    this.bloodSugar = 0,
  });

  factory VitalSigns.fromJson(Map<String, dynamic> json) {
    return VitalSigns(
      bloodPressure: json['bloodPressure'] ?? "",
      heartRate: json['heartRate'] ?? 0,
      bloodSugar: json['bloodSugar'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'bloodPressure': bloodPressure,
      'heartRate': heartRate,
      'bloodSugar': bloodSugar,
    };
  }
}

class Consultation {
  final String id;
  final String patientId;
  final String medecinId;
  final String motif;
  final String diagnostic;
  final String traitement;
  final VitalSigns vitalSigns;

  Consultation({
    required this.id,
    required this.patientId,
    required this.medecinId,
    required this.motif,
    required this.diagnostic,
    this.traitement = "",
    required this.vitalSigns,
  });

  factory Consultation.fromJson(Map<String, dynamic> json) {
    return Consultation(
      id: json['id'],
      patientId: json['patientId'],
      medecinId: json['medecinId'],
      motif: json['motif'],
      diagnostic: json['diagnostic'],
      traitement: json['traitement'] ?? "",
      vitalSigns: VitalSigns.fromJson(json['vitalSigns'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'patientId': patientId,
      'medecinId': medecinId,
      'motif': motif,
      'diagnostic': diagnostic,
      'traitement': traitement,
      'vitalSigns': vitalSigns.toJson(),
    };
  }
}
