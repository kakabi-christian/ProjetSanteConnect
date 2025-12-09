// lib/models/consultation.dart

import 'package:sante_connect_app/models/medecin.dart';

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
  final Medecin? medecin; // <-- Ajouter ça
 

  Consultation({
    required this.id,
    required this.patientId,
    required this.medecinId,
    required this.motif,
    required this.diagnostic,
    this.traitement = "",
    required this.vitalSigns,
    this.medecin,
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
      'motif': motif,
      'diagnostic': diagnostic,
      'traitement': traitement,
      'vitalSigns': vitalSigns.toJson(),
      'medecin': medecin?.toJson(), // <-- serialize si présent

    };
  }
}
