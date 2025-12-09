// lib/models/user.dart

class User {
  final String? id;
  final String nom;
  final String prenom;
  final String email;
  final String telephone;
  final String password; // ajouté ici
  final String role;
  final String sexe;

  User({
    this.id,
    required this.nom,
    required this.prenom,
    required this.email,
    required this.telephone,
    required this.password, // obligatoire
    this.role = "PATIENT",
    required this.sexe,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      nom: json['nom'],
      prenom: json['prenom'],
      email: json['email'],
      telephone: json['telephone'],
      password: json['password'], // récupéré depuis le JSON
      role: json['role'] ?? "PATIENT",
      sexe: json['sexe'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nom': nom,
      'prenom': prenom,
      'email': email,
      'telephone': telephone,
      'password': password, // ajouté pour l'envoi au backend
      'role': role,
      'sexe': sexe,
    };
  }
}
