// lib/models/dossier_medical.dart

class Medication {
  final String name;
  final String dose;
  final String frequency;

  Medication({
    required this.name,
    required this.dose,
    required this.frequency,
  });

  factory Medication.fromJson(Map<String, dynamic> json) {
    return Medication(
      name: json['name'],
      dose: json['dose'],
      frequency: json['frequency'],
      
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'dose': dose,
      'frequency': frequency,
    };
  }
}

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

class DossierMedical {
  final String id;
  final String patientId;
  final List<String> allergies;
  final List<Medication> medications;
  final VitalSigns vitalSigns;
  final String doctorNotes;

  DossierMedical({
    required this.id,
    required this.patientId,
    this.allergies = const [],
    this.medications = const [],
    required this.vitalSigns,
    this.doctorNotes = "",
  });

  factory DossierMedical.fromJson(Map<String, dynamic> json) {
    return DossierMedical(
      id: json['id'],
      patientId: json['patientId'],
      allergies: List<String>.from(json['allergies'] ?? []),
      medications: (json['medications'] as List<dynamic>? ?? [])
          .map((e) => Medication.fromJson(e))
          .toList(),
      vitalSigns: VitalSigns.fromJson(json['vitalSigns'] ?? {}),
      doctorNotes: json['doctorNotes'] ?? "",
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'patientId': patientId,
      'allergies': allergies,
      'medications': medications.map((e) => e.toJson()).toList(),
      'vitalSigns': vitalSigns.toJson(),
      'doctorNotes': doctorNotes,
    };
  }
  
}
