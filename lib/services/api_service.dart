//lib/services/api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:sante_connect_app/models/consultation.dart';
import 'package:sante_connect_app/models/dossier_medical.dart' hide VitalSigns;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../models/rendezvous.dart';
import '../models/patient.dart';
import '../models/medecin.dart';

class ApiService {
  static const String baseUrl = "http://localhost:5000/api"; 
  // static const String baseUrl = "http://10.60.244.172:5000/api"; 

  static Future<String?> _getToken() async {
    print('🔑 Début de la récupération du Token...');
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwt_token');
    if (token != null) {
      print('💎 Token récupéré: OK (non-null)');
    } else {
      print('❌ Token récupéré: NULL');
    }
    return token;
  }

  // REGISTER
  static Future<bool> registerUser(User user, String password) async {
    final url = Uri.parse("$baseUrl/auth/register");
    print('➡️ REGISTER - Envoi vers: $url');
    final body = jsonEncode({
      "nom": user.nom,
      "prenom": user.prenom,
      "email": user.email,
      "telephone": user.telephone,
      "password": "HIDDEN", // Ne pas logguer le mot de passe
      "role": user.role,
      "sexe": user.sexe,
    });
    print('📦 REGISTER - Body envoyé: $body');

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: body,
      );
      print('⬅️ REGISTER - Statut de la réponse: ${response.statusCode}');

      if (response.statusCode == 201) {
        print('✅ REGISTER - Inscription réussie.');
        return true; // inscription réussie
      } else {
        print("❌ Erreur inscription - Code: ${response.statusCode}, Body: ${response.body}");
        return false;
      }
    } catch (e) {
      print("🚨 Exception inscription: $e");
      return false;
    }
  }

  // LOGIN
  static Future<Map<String, dynamic>?> loginUser(
    String email,
    String password,
  ) async {
    final url = Uri.parse("$baseUrl/auth/login");
    print('➡️ LOGIN - Envoi vers: $url');
    final body = jsonEncode({"email": email, "password": "HIDDEN"});
    print('📦 LOGIN - Body envoyé (email seulement): ${jsonEncode({"email": email})}');


    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"email": email, "password": password}),
      );
      print('⬅️ LOGIN - Statut de la réponse: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('✅ LOGIN - Connexion réussie, Données reçues.');
        // print('📊 LOGIN - Data: ${data.toString()}'); // Optionnel, si on veut voir toutes les données
        return {
          "token": data["token"],
          "user": data["user"], // données du user sans mot de passe
        };
      } else {
        print("❌ Erreur login - Code: ${response.statusCode}, Body: ${response.body}");
        return null;
      }
    } catch (e) {
      print("🚨 Exception login: $e");
      return null;
    }
  }

  // CRÉER RENDEZ-VOUS
  static Future<Rendezvous?> createRendezvous(
    String patientId,
    String medecinId,
    String date,
    String notes,
  ) async {
    final token = await _getToken();
    if (token == null) {
      print('🛑 CRÉER RDV - Token manquant.');
      return null;
    }
    final url = Uri.parse("$baseUrl/rendezvous");
    print('➡️ CRÉER RDV - Envoi vers: $url');
    final body = jsonEncode({
      "patientId": patientId,
      "medecinId": medecinId,
      "date": date,
      "notes": notes,
    });
    print('📦 CRÉER RDV - Body: $body');


    try {
      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: body,
      );
      print('⬅️ CRÉER RDV - Statut de la réponse: ${response.statusCode}');

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body)['rendezvous'];
        print('✅ CRÉER RDV - Création réussie.');
        return Rendezvous.fromJson(data);
      } else {
        print("❌ Erreur création rendez-vous - Code: ${response.statusCode}, Body: ${response.body}");
        return null;
      }
    } catch (e) {
      print("🚨 Exception création rendez-vous: $e");
      return null;
    }
  }

  // LISTER LES RENDEZ-VOUS D'UN PATIENT
static Future<List<Rendezvous>?> getRendezvousByPatient(
  String patientId,
) async {
  print('🌀 GET RDV PATIENT - Début de la fonction avec patientId: $patientId');

  final token = await _getToken();
  if (token == null) {
    print('🛑 GET RDV PATIENT - Token manquant.');
    return null;
  }
  print('🔑 GET RDV PATIENT - Token récupéré: $token');

  final url = Uri.parse("$baseUrl/rendezvous/patient/$patientId");
  print('➡️ GET RDV PATIENT - Envoi vers: $url');

  try {
    final response = await http.get(
      url,
      headers: {"Authorization": "Bearer $token"},
    );
    print('⬅️ GET RDV PATIENT - Statut de la réponse: ${response.statusCode}');
    print('📦 GET RDV PATIENT - Body de la réponse: ${response.body}');

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      print('✅ GET RDV PATIENT - Type JSON reçu: ${data.runtimeType}');

      if (data is List && data.isNotEmpty) {
        print('✅ GET RDV PATIENT - ${data.length} rendez-vous récupérés.');
        print('📦 JSON BRUT du premier RDV: ${data[0]}');

        if (data[0] is Map) {
          print('📦 Champ medecin du premier RDV: ${data[0]['medecin']}');
        } else {
          print('⚠️ Premier élément du JSON n’est pas un Map.');
        }

        final rendezvousList = data.map((json) {
          print('🔹 Conversion RDV JSON -> Objet Dart: $json');
          return Rendezvous.fromJson(json);
        }).toList();

        print('✅ GET RDV PATIENT - Liste Dart créée avec ${rendezvousList.length} objets.');
        return rendezvousList;
      } else {
        print('⚠️ GET RDV PATIENT - Liste vide ou format inattendu.');
        return [];
      }
    } else {
      print("❌ GET RDV PATIENT - Erreur HTTP: ${response.statusCode}");
      return null;
    }
  } catch (e, stackTrace) {
    print("🚨 Exception récupération rendez-vous patient: $e");
    print('📝 StackTrace: $stackTrace');
    return null;
  }
}

  // LISTER LES RENDEZ-VOUS D'UN MÉDECIN
  static Future<List<Rendezvous>?> getRendezvousByMedecin(
    String medecinId,
  ) async {
    final token = await _getToken();
    if (token == null) {
      print('🛑 GET RDV MÉDECIN - Token manquant.');
      return null;
    }
    final url = Uri.parse("$baseUrl/rendezvous/medecin/$medecinId");
    print('➡️ GET RDV MÉDECIN - Envoi vers: $url');


    try {
      final response = await http.get(
        url,
        headers: {"Authorization": "Bearer $token"},
      );
      print('⬅️ GET RDV MÉDECIN - Statut de la réponse: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as List;
        print('✅ GET RDV MÉDECIN - ${data.length} rendez-vous récupérés.');
        return data.map((json) => Rendezvous.fromJson(json)).toList();
      } else {
        print("❌ Erreur récupération rendez-vous médecin - Code: ${response.statusCode}, Body: ${response.body}");
        return null;
      }
    } catch (e) {
      print("🚨 Exception récupération rendez-vous médecin: $e");
      return null;
    }
  }

  // METTRE À JOUR LE STATUT D'UN RENDEZ-VOUS
  static Future<bool> updateRendezvousStatus(
    String rendezvousId,
    String status,
  ) async {
    final token = await _getToken();
    if (token == null) {
      print('🛑 UPDATE RDV STATUS - Token manquant.');
      return false;
    }
    final url = Uri.parse("$baseUrl/rendezvous/$rendezvousId");
    print('➡️ UPDATE RDV STATUS - Envoi vers: $url avec statut: $status');


    try {
      final response = await http.put(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode({"status": status}),
      );
      print('⬅️ UPDATE RDV STATUS - Statut de la réponse: ${response.statusCode}');

      if (response.statusCode == 200) {
        print('✅ UPDATE RDV STATUS - Mise à jour réussie.');
        return true;
      } else {
        print("❌ Erreur mise à jour rendez-vous - Code: ${response.statusCode}, Body: ${response.body}");
        return false;
      }
    } catch (e) {
      print("🚨 Exception mise à jour rendez-vous: $e");
      return false;
    }
  }


  // ----------------- MEDECINS -----------------
  // Récupérer tous les médecins
  static Future<List<Medecin>?> getAllMedecins() async {
    final url = Uri.parse("$baseUrl/medecins/list");
    print('➡️ GET ALL MEDECINS - Envoi vers: $url');


    try {
      final response = await http.get(url);
      print('⬅️ GET ALL MEDECINS - Statut de la réponse: ${response.statusCode}');
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as List;
        print('✅ GET ALL MEDECINS - ${data.length} médecins récupérés.');
        return data.map((json) => Medecin.fromJson(json)).toList();
      } else {
        print("❌ Erreur récupération médecins - Code: ${response.statusCode}, Body: ${response.body}");
        return null;
      }
    } catch (e) {
      print("🚨 Exception récupération médecins: $e");
      return null;
    }
  }

  // Récupérer des médecins par spécialité
  static Future<List<Medecin>?> getMedecinsBySpecialite(String specialite) async {
    final url = Uri.parse("$baseUrl/medecins/specialite/$specialite");
    print('➡️ GET MEDECINS PAR SPÉCIALITÉ - Envoi vers: $url (Spécialité: $specialite)');

    try {
      final response = await http.get(url);
      print('⬅️ GET MEDECINS PAR SPÉCIALITÉ - Statut de la réponse: ${response.statusCode}');
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as List;
        print('✅ GET MEDECINS PAR SPÉCIALITÉ - ${data.length} médecins récupérés.');
        return data.map((json) => Medecin.fromJson(json)).toList();
      } else {
        print("❌ Erreur récupération médecins par spécialité - Code: ${response.statusCode}, Body: ${response.body}");
        return null;
      }
    } catch (e) {
      print("🚨 Exception récupération médecins par spécialité: $e");
      return null;
    }
  }

  // LISTER TOUS LES PATIENTS
  static Future<List<Patient>?> getAllPatients() async {
    final token = await _getToken();
    if (token == null) {
      print('🛑 GET ALL PATIENTS - Token manquant.');
      return null;
    }
    final url = Uri.parse("$baseUrl/patients");
    print('➡️ GET ALL PATIENTS - Envoi vers: $url');

    try {
      final response = await http.get(
        url,
        headers: {"Authorization": "Bearer $token"},
      );
      print('⬅️ GET ALL PATIENTS - Statut de la réponse: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as List;
        print('✅ GET ALL PATIENTS - ${data.length} patients récupérés.');
        return data.map((json) => Patient.fromJson(json)).toList();
      } else {
        print("❌ Erreur récupération patients - Code: ${response.statusCode}, Body: ${response.body}");
        return null;
      }
    } catch (e) {
      print("🚨 Exception récupération patients: $e");
      return null;
    }
  }

  // RÉCUPÉRER UN PATIENT PAR ID
  static Future<Patient?> getPatientById(String id) async {
    final token = await _getToken();
    if (token == null) {
      print('🛑 GET PATIENT BY ID - Token manquant.');
      return null;
    }
    final url = Uri.parse("$baseUrl/patients/$id");
    print('➡️ GET PATIENT BY ID - Envoi vers: $url (ID: $id)');

    try {
      final response = await http.get(
        url,
        headers: {"Authorization": "Bearer $token"},
      );
      print('⬅️ GET PATIENT BY ID - Statut de la réponse: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('✅ GET PATIENT BY ID - Patient récupéré.');
        return Patient.fromJson(data);
      } else {
        print("❌ Erreur récupération patient par ID - Code: ${response.statusCode}, Body: ${response.body}");
        return null;
      }
    } catch (e) {
      print("🚨 Exception récupération patient par ID: $e");
      return null;
    }
  }

  // RÉCUPÉRER UN PATIENT PAR USER ID
  static Future<Patient?> getPatientByUserId(String userId) async {
    final token = await _getToken();
    if (token == null) {
      print('🛑 GET PATIENT BY USER ID - Token manquant.');
      return null;
    }
    final url = Uri.parse("$baseUrl/patients/user/$userId");
    print('➡️ GET PATIENT BY USER ID - Envoi vers: $url (UserID: $userId)');

    try {
      final response = await http.get(
        url,
        headers: {"Authorization": "Bearer $token"},
      );
      print('⬅️ GET PATIENT BY USER ID - Statut de la réponse: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('✅ GET PATIENT BY USER ID - Patient récupéré.');
        return Patient.fromJson(data);
      } else {
        print("❌ Erreur récupération patient par userId - Code: ${response.statusCode}, Body: ${response.body}");
        return null;
      }
    } catch (e) {
      print("🚨 Exception récupération patient par userId: $e");
      return null;
    }
  }

  // METTRE À JOUR UN PATIENT
  static Future<Patient?> updatePatient(
    String patientId, {
    double? poids,
    double? taille,
    String? groupeSanguin,
  }) async {
    final token = await _getToken();
    if (token == null) {
      print('🛑 UPDATE PATIENT - Token manquant.');
      return null;
    }
    final url = Uri.parse("$baseUrl/patients/$patientId");
    final body = jsonEncode({
      "poids": poids,
      "taille": taille,
      "groupeSanguin": groupeSanguin,
    });
    print('➡️ UPDATE PATIENT - Envoi vers: $url (ID: $patientId)');
    print('📦 UPDATE PATIENT - Body: $body');

    try {
      final response = await http.put(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: body,
      );
      print('⬅️ UPDATE PATIENT - Statut de la réponse: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body)['updated'];
        print('✅ UPDATE PATIENT - Mise à jour réussie.');
        return Patient.fromJson(data);
      } else {
        print("❌ Erreur mise à jour patient - Code: ${response.statusCode}, Body: ${response.body}");
        return null;
      }
    } catch (e) {
      print("🚨 Exception mise à jour patient: $e");
      return null;
    }
  }
  // ================= DOSSIER MÉDICAL =================

  // CRÉER UN DOSSIER MÉDICAL
  static Future<DossierMedical?> createDossier({
    required String patientId,
    List<String> allergies = const [],
    List<Medication> medications = const [],
    required VitalSigns vitalSigns,
    String doctorNotes = "",
  }) async {
    final token = await _getToken();
    if (token == null) {
      print('🛑 CRÉER DOSSIER - Token manquant.');
      return null;
    }
    final url = Uri.parse("$baseUrl/dossiers");
    final body = jsonEncode({
      "patientId": patientId,
      "allergies": allergies,
      "medications": medications.map((e) => e.toJson()).toList(),
      "vitalSigns": vitalSigns.toJson(),
      "doctorNotes": doctorNotes,
    });
    print('➡️ CRÉER DOSSIER - Envoi vers: $url (Patient ID: $patientId)');
    print('📦 CRÉER DOSSIER - Body (partiel pour lisibilité): ${body.substring(0, body.length > 200 ? 200 : body.length)}...');

    try {
      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: body,
      );
      print('⬅️ CRÉER DOSSIER - Statut de la réponse: ${response.statusCode}');

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body)['dossier'];
        print('✅ CRÉER DOSSIER - Création réussie.');
        return DossierMedical.fromJson(data);
      } else {
        print("❌ Erreur création dossier - Code: ${response.statusCode}, Body: ${response.body}");
        return null;
      }
    } catch (e) {
      print("🚨 Exception création dossier: $e");
      return null;
    }
  }

  // LISTER TOUS LES DOSSIERS
  static Future<List<DossierMedical>?> getAllDossiers() async {
    final token = await _getToken();
    if (token == null) {
      print('🛑 GET ALL DOSSIERS - Token manquant.');
      return null;
    }
    final url = Uri.parse("$baseUrl/dossiers");
    print('➡️ GET ALL DOSSIERS - Envoi vers: $url');

    try {
      final response = await http.get(
        url,
        headers: {"Authorization": "Bearer $token"},
      );
      print('⬅️ GET ALL DOSSIERS - Statut de la réponse: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as List;
        print('✅ GET ALL DOSSIERS - ${data.length} dossiers récupérés.');
        return data.map((json) => DossierMedical.fromJson(json)).toList();
      } else {
        print("❌ Erreur récupération dossiers - Code: ${response.statusCode}, Body: ${response.body}");
        return null;
      }
    } catch (e) {
      print("🚨 Exception récupération dossiers: $e");
      return null;
    }
  }

  // RÉCUPÉRER LES DOSSIERS D’UN PATIENT
  static Future<List<DossierMedical>?> getDossiersByPatient(
    String patientId,
  ) async {
    final token = await _getToken();
    if (token == null) {
      print('🛑 GET DOSSIERS PATIENT - Token manquant.');
      return null;
    }
    final url = Uri.parse("$baseUrl/dossiers/patient/$patientId");
    print('➡️ GET DOSSIERS PATIENT - Envoi vers: $url (Patient ID: $patientId)');

    try {
      final response = await http.get(
        url,
        headers: {"Authorization": "Bearer $token"},
      );
      print('⬅️ GET DOSSIERS PATIENT - Statut de la réponse: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as List;
        print('✅ GET DOSSIERS PATIENT - ${data.length} dossiers récupérés.');
        return data.map((json) => DossierMedical.fromJson(json)).toList();
      } else {
        print("❌ Erreur récupération dossiers patient - Code: ${response.statusCode}, Body: ${response.body}");
        return null;
      }
    } catch (e) {
      print("🚨 Exception récupération dossiers patient: $e");
      return null;
    }
  }

  // METTRE À JOUR UN DOSSIER MÉDICAL
  static Future<DossierMedical?> updateDossier(
    String dossierId, {
    List<String>? allergies,
    List<Medication>? medications,
    VitalSigns? vitalSigns,
    String? doctorNotes,
  }) async {
    final token = await _getToken();
    if (token == null) {
      print('🛑 UPDATE DOSSIER - Token manquant.');
      return null;
    }
    final url = Uri.parse("$baseUrl/dossiers/$dossierId");
    final body = jsonEncode({
      if (allergies != null) "allergies": allergies,
      if (medications != null)
        "medications": medications.map((e) => e.toJson()).toList(),
      if (vitalSigns != null) "vitalSigns": vitalSigns.toJson(),
      if (doctorNotes != null) "doctorNotes": doctorNotes,
    });
    print('➡️ UPDATE DOSSIER - Envoi vers: $url (Dossier ID: $dossierId)');
    print('📦 UPDATE DOSSIER - Body (partiel pour lisibilité): ${body.substring(0, body.length > 200 ? 200 : body.length)}...');

    try {
      final response = await http.put(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: body,
      );
      print('⬅️ UPDATE DOSSIER - Statut de la réponse: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body)['updated'];
        print('✅ UPDATE DOSSIER - Mise à jour réussie.');
        return DossierMedical.fromJson(data);
      } else {
        print("❌ Erreur mise à jour dossier - Code: ${response.statusCode}, Body: ${response.body}");
        return null;
      }
    } catch (e) {
      print("🚨 Exception mise à jour dossier: $e");
      return null;
    }
  }

  // SUPPRIMER UN DOSSIER MÉDICAL
  static Future<bool> deleteDossier(String dossierId) async {
    final token = await _getToken();
    if (token == null) {
      print('🛑 DELETE DOSSIER - Token manquant.');
      return false;
    }
    final url = Uri.parse("$baseUrl/dossiers/$dossierId");
    print('➡️ DELETE DOSSIER - Envoi vers: $url (Dossier ID: $dossierId)');

    try {
      final response = await http.delete(
        url,
        headers: {"Authorization": "Bearer $token"},
      );
      print('⬅️ DELETE DOSSIER - Statut de la réponse: ${response.statusCode}');

      if (response.statusCode == 200) {
        print('✅ DELETE DOSSIER - Suppression réussie.');
        return true;
      } else {
        print("❌ Erreur suppression dossier - Code: ${response.statusCode}, Body: ${response.body}");
        return false;
      }
    } catch (e) {
      print("🚨 Exception suppression dossier: $e");
      return false;
    }
  }

  // ================= CONSULTATION =================

  // CRÉER UNE CONSULTATION
  static Future<Consultation?> createConsultation({
    required String patientId,
    required String medecinId,
    required String motif,
    required String diagnostic,
    String traitement = "",
    required VitalSigns vitalSigns,
  }) async {
    final token = await _getToken();
    if (token == null) {
      print('🛑 CRÉER CONSULTATION - Token manquant.');
      return null;
    }
    final url = Uri.parse("$baseUrl/consultations");
    final body = jsonEncode({
      "patientId": patientId,
      "medecinId": medecinId,
      "motif": motif,
      "diagnostic": diagnostic,
      "traitement": traitement,
      "vitalSigns": vitalSigns.toJson(),
    });
    print('➡️ CRÉER CONSULTATION - Envoi vers: $url (Patient ID: $patientId, Medecin ID: $medecinId)');
    print('📦 CRÉER CONSULTATION - Body (partiel pour lisibilité): ${body.substring(0, body.length > 200 ? 200 : body.length)}...');

    try {
      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: body,
      );
      print('⬅️ CRÉER CONSULTATION - Statut de la réponse: ${response.statusCode}');

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body)['consultation'];
        print('✅ CRÉER CONSULTATION - Création réussie.');
        return Consultation.fromJson(data);
      } else {
        print("❌ Erreur création consultation - Code: ${response.statusCode}, Body: ${response.body}");
        return null;
      }
    } catch (e) {
      print("🚨 Exception création consultation: $e");
      return null;
    }
  }

  // LISTER TOUTES LES CONSULTATIONS
  static Future<List<Consultation>?> getAllConsultations() async {
    final token = await _getToken();
    if (token == null) {
      print('🛑 GET ALL CONSULTATIONS - Token manquant.');
      return null;
    }
    final url = Uri.parse("$baseUrl/consultations");
    print('➡️ GET ALL CONSULTATIONS - Envoi vers: $url');

    try {
      final response = await http.get(
        url,
        headers: {"Authorization": "Bearer $token"},
      );
      print('⬅️ GET ALL CONSULTATIONS - Statut de la réponse: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as List;
        print('✅ GET ALL CONSULTATIONS - ${data.length} consultations récupérées.');
        return data.map((json) => Consultation.fromJson(json)).toList();
      } else {
        print("❌ Erreur récupération consultations - Code: ${response.statusCode}, Body: ${response.body}");
        return null;
      }
    } catch (e) {
      print("🚨 Exception récupération consultations: $e");
      return null;
    }
  }

  // LISTER LES CONSULTATIONS D’UN PATIENT
  static Future<List<Consultation>?> getConsultationsByPatient(
  String patientId,
) async {
  print("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");
  print("📌 [GET CONSULTATIONS PATIENT] Début de la requête");
  print("🆔 Patient ID reçu (argument): $patientId");

  // Récupérer le token
  final token = await _getToken();
  print("🔑 Token récupéré: ${token != null ? token.substring(0, 15) + '...' : 'Aucun !'}");

  if (token == null) {
    print('🛑 [GET CONSULTATIONS PATIENT] ERREUR : Token manquant.');
    return null;
  }

  // Préparer l'URL
  final url = Uri.parse("$baseUrl/consultations/patient/$patientId");

  print("➡️ Envoi GET vers: $url");
  print("📤 Headers envoyés: Authorization: Bearer <token>");

  try {
    final response = await http.get(
      url,
      headers: {"Authorization": "Bearer $token"},
    );

    print("⬅️ [GET CONSULTATIONS PATIENT] Statut HTTP reçu: ${response.statusCode}");
    print("📥 Réponse brute: ${response.body}");

    // Si succès
    if (response.statusCode == 200) {
      print("📦 Tentative décodage JSON…");

      dynamic decoded;
      try {
        decoded = jsonDecode(response.body);
      } catch (e) {
        print("❌ ERREUR JSON : Impossible de décoder la réponse → $e");
        return null;
      }

      if (decoded is! List) {
        print("⚠️ ERREUR : JSON reçu n'est pas un tableau ! Type: ${decoded.runtimeType}");
        return null;
      }

      print("📊 Nombre de consultations reçues: ${decoded.length}");

      if (decoded.isEmpty) {
        print("ℹ️ Aucun résultat trouvé pour ce patient.");
        return [];
      }

      // Log détaillé des premières entrées
      for (int i = 0; i < decoded.length; i++) {
        print("📝 Consultation index $i : ${decoded[i]}");
      }

      print("🔄 Conversion JSON → List<Consultation>…");

      try {
        final consultations = decoded
            .map((json) => Consultation.fromJson(json))
            .toList();

        print("✅ Conversion réussie !");
        print("📚 Total objets Consultation créés: ${consultations.length}");
        print("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");

        return consultations;
      } catch (e) {
        print("❌ ERREUR conversion Consultation.fromJson : $e");
        return null;
      }

    } else {
      print("❌ [GET CONSULTATIONS PATIENT] Erreur serveur !");
      print("📌 Code: ${response.statusCode}");
      print("📌 Body: ${response.body}");
      print("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");
      return null;
    }

  } catch (e) {
    print("🚨 Exception réseau lors de la récupération consultations: $e");
    print("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");
    return null;
  }
}


  // LISTER LES CONSULTATIONS D’UN MÉDECIN
  static Future<List<Consultation>?> getConsultationsByMedecin(
    String medecinId,
  ) async {
    final token = await _getToken();
    if (token == null) {
      print('🛑 GET CONSULTATIONS MÉDECIN - Token manquant.');
      return null;
    }
    final url = Uri.parse("$baseUrl/consultations/medecin/$medecinId");
    print('➡️ GET CONSULTATIONS MÉDECIN - Envoi vers: $url (Medecin ID: $medecinId)');

    try {
      final response = await http.get(
        url,
        headers: {"Authorization": "Bearer $token"},
      );
      print('⬅️ GET CONSULTATIONS MÉDECIN - Statut de la réponse: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as List;
        print('✅ GET CONSULTATIONS MÉDECIN - ${data.length} consultations récupérées.');
        return data.map((json) => Consultation.fromJson(json)).toList();
      } else {
        print("❌ Erreur récupération consultations médecin - Code: ${response.statusCode}, Body: ${response.body}");
        return null;
      }
    } catch (e) {
      print("🚨 Exception récupération consultations médecin: $e");
      return null;
    }
  }
  // ----- Récupérer le profil -----
  static Future<Map<String, dynamic>?> getProfile() async {
    final token = await _getToken();
    if (token == null) {
      print('🛑 GET PROFILE - Token manquant.');
      return null;
    }

    final url = Uri.parse("$baseUrl/profile");
    print('➡️ GET PROFILE - Envoi vers: $url');
    try {
      final response = await http.get(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      );
      print('⬅️ GET PROFILE - Statut de la réponse: ${response.statusCode}');

      if (response.statusCode == 200) {
        print('✅ GET PROFILE - Profil récupéré.');
        return jsonDecode(response.body);
      } else {
        print("❌ Erreur getProfile - Code: ${response.statusCode}, Body: ${response.body}");
        return null;
      }
    } catch (e) {
      print("🚨 Exception getProfile: $e");
      return null;
    }
  }

  // ----- Mettre à jour le profil -----
  static Future<bool> updateProfile(Map<String, dynamic> updates) async {
    final token = await _getToken();
    if (token == null) {
      print('🛑 UPDATE PROFILE - Token manquant.');
      return false;
    }

    final url = Uri.parse("$baseUrl/profile");
    print('➡️ UPDATE PROFILE - Envoi vers: $url');
    print('📦 UPDATE PROFILE - Body: ${jsonEncode(updates)}');

    try {
      final response = await http.put(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode(updates),
      );
      print('⬅️ UPDATE PROFILE - Statut de la réponse: ${response.statusCode}');

      if (response.statusCode == 200) {
        print('✅ UPDATE PROFILE - Mise à jour réussie.');
        return true;
      } else {
        print("❌ Erreur updateProfile - Code: ${response.statusCode}, Body: ${response.body}");
        return false;
      }
    } catch (e) {
      print("🚨 Exception updateProfile: $e");
      return false;
    }
  }

  // ----- Changer le mot de passe -----
  static Future<bool> changePassword(String oldPassword, String newPassword) async {
    final token = await _getToken();
    if (token == null) {
      print('🛑 CHANGE PASSWORD - Token manquant.');
      return false;
    }

    final url = Uri.parse("$baseUrl/profile/password");
    print('➡️ CHANGE PASSWORD - Envoi vers: $url');
    print('📦 CHANGE PASSWORD - Body (mots de passe masqués)');

    try {
      final response = await http.put(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode({
          "oldPassword": oldPassword, // Envoyé, mais pas loggué explicitement
          "newPassword": newPassword, // Envoyé, mais pas loggué explicitement
        }),
      );
      print('⬅️ CHANGE PASSWORD - Statut de la réponse: ${response.statusCode}');

      if (response.statusCode == 200) {
        print('✅ CHANGE PASSWORD - Changement de mot de passe réussi.');
        return true;
      } else {
        print("❌ Erreur changePassword - Code: ${response.statusCode}, Body: ${response.body}");
        return false;
      }
    } catch (e) {
      print("🚨 Exception changePassword: $e");
      return false;
    }
  }
}