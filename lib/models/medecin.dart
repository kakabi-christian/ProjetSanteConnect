  // lib/models/medecin.dart

  class Medecin {
    final String id;
    final String userId;
    final String specialite;
    final String bureau;

    Medecin({
      required this.id,
      required this.userId,
      required this.specialite,
      this.bureau = "",
    });

    factory Medecin.fromJson(Map<String, dynamic> json) {
      return Medecin(
        id: json['id'],
        userId: json['userId'],
        specialite: json['specialite'],
        bureau: json['bureau'] ?? "",
      );
    }

    Map<String, dynamic> toJson() {
      return {
        'id': id,
        'userId': userId,
        'specialite': specialite,
        'bureau': bureau,
      };
    }
  }
