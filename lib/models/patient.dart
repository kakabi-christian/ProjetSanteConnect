class Patient {
  final String id;
  final String userId;
  final double? poids;
  final double? taille;
  final String? groupeSanguin;

  Patient({
    required this.id,
    required this.userId,
    this.poids,
    this.taille,
    this.groupeSanguin,
  });

  // Convertir JSON (API) en objet Patient
  factory Patient.fromJson(Map<String, dynamic> json) {
    String userIdStr;

    // Vérifier si userId est un objet (Map) ou une String
    if (json['userId'] is Map) {
      // MongoDB renvoie un ObjectId { _id: "..." }
      userIdStr = json['userId']['_id'] ?? '';
    } else {
      userIdStr = json['userId'] ?? '';
    }

    return Patient(
      id: json['id'] ?? '',
      userId: userIdStr,
      poids: (json['poids'] != null) ? json['poids'].toDouble() : null,
      taille: (json['taille'] != null) ? json['taille'].toDouble() : null,
      groupeSanguin: json['groupeSanguin'],
    );
  }

  // Convertir un objet Patient en JSON (pour envoyer à l'API)
/*************  ✨ Windsurf Command ⭐  *************/
  /// Convertit un objet Patient en JSON (pour envoyer à l'API)
  /// 
  /// Retourne un Map<String, dynamic> contenant les informations du patient.
  /// 
  /// Les clés du Map sont les suivantes:
  /// - id: l'ID du patient
  /// - userId: l'ID de l'utilisateur lié au patient
  /// - poids: le poids du patient (en kg)
  /// - taille: la taille du patient (en m)
  /// - groupeSanguin: le groupe sanguin du patient
/*******  527cd368-7527-4570-bb81-e0e5f9f88900  *******/
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'poids': poids,
      'taille': taille,
      'groupeSanguin': groupeSanguin,
    };
  }
}
