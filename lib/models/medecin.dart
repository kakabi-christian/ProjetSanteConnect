// lib/models/medecin.dart

class Medecin {
  final String id;
  final String userId;
  final String specialite;
  final String bureau;
  
  // ⚡ Ajoute les infos du médecin
  final String? nom;
  final String? prenom;
  final String? email;
  final String? telephone;

  Medecin({
    required this.id,
    required this.userId,
    required this.specialite,
    this.bureau = "",
    this.nom,
    this.prenom,
    this.email,
    this.telephone,
  });

  factory Medecin.fromJson(Map<String, dynamic> json) {
    return Medecin(
      id: json['id'] ?? json['userId'] ?? '', // Flexible pour différents formats
      userId: json['userId'] ?? json['id'] ?? '',
      specialite: json['specialite'] ?? '',
      bureau: json['bureau'] ?? "",
      nom: json['nom'],
      prenom: json['prenom'],
      email: json['email'],
      telephone: json['telephone'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'specialite': specialite,
      'bureau': bureau,
      'nom': nom,
      'prenom': prenom,
      'email': email,
      'telephone': telephone,
    };
  }

  // ⚡ Helper pour afficher le nom complet
  String get nomComplet {
    if (nom != null && prenom != null) {
      return 'Dr. $prenom $nom';
    }
    return 'Dr. ${userId}';
  }
}