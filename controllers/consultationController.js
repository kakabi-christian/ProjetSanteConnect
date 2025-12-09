const Consultation = require("../models/Consultation");
const User = require("../models/User");

// ================= CONSULTATION =================

// Ajouter une consultation
exports.createConsultation = async (req, res) => {
  try {
    console.log("📥 [CREATE] Requête reçue :", req.body);

    const { patientId, medecinId, motif, diagnostic, traitement, vitalSigns } = req.body;

    const consultation = await Consultation.create({
      patientId,  // UUID string
      medecinId,  // UUID string
      motif,
      diagnostic,
      traitement,
      vitalSigns
    });

    console.log("✅ [CREATE] Consultation créée :", consultation);

    res.status(201).json({
      message: "Consultation ajoutée avec succès",
      consultation,
    });
  } catch (err) {
    console.error("❌ [CREATE] Erreur :", err.message);
    res.status(500).json({ message: err.message });
  }
};

// Lister toutes les consultations (admin)
exports.getAllConsultations = async (req, res) => {
  try {
    console.log("📥 [GET ALL] Récupération de toutes les consultations...");

    const consultations = await Consultation.find();

    console.log(`✅ [GET ALL] ${consultations.length} consultations trouvées.`);

    res.json(consultations);
  } catch (err) {
    console.error("❌ [GET ALL] Erreur :", err.message);
    res.status(500).json({ message: err.message });
  }
};

// Lister les consultations du patient connecté
exports.getConsultationsByPatient = async (req, res) => {
  try {
    // ⚡ ID du patient contenu dans le token JWT
    const patientId = req.user.id;
    console.log("📥 [GET BY PATIENT] ID patient depuis token :", patientId);

    // Récupérer les consultations du patient
    const consultations = await Consultation.find({ patientId });

    console.log(`📄 [GET BY PATIENT] ${consultations.length} consultations trouvées.`);

    const result = [];

    // Pour chaque consultation → récupérer les infos du médecin (UUID)
    for (const c of consultations) {
      console.log("\n📌 Consultation :", c.id);
      console.log("➡️ medecinId (UUID) :", c.medecinId);

      // Chercher le médecin dans la collection User via son champ UUID "id"
      const medecin = await User.findOne({ id: c.medecinId });

      if (medecin) {
        console.log("👨‍⚕️ Médecin trouvé :", medecin.prenom, medecin.nom);
      } else {
        console.log("❌ Aucun médecin trouvé pour cet ID UUID !");
      }

      // Construire l'objet final envoyé au client
      result.push({
        ...c._doc,
        medecin: medecin
          ? {
              id: medecin.id,
              nom: medecin.nom,
              prenom: medecin.prenom,
              email: medecin.email,
              telephone: medecin.telephone,
              specialite: medecin.specialite,
            }
          : null
      });
    }

    console.log("\n🚀 [GET BY PATIENT] Envoi des données finales au client.");
    res.json(result);

  } catch (err) {
    console.error("❌ [GET BY PATIENT] Erreur :", err.message);
    res.status(500).json({ message: err.message });
  }
};

// Lister les consultations d’un médecin
exports.getConsultationsByMedecin = async (req, res) => {
  try {
    console.log("📥 [GET BY MEDECIN] ID médecin :", req.params.medecinId);

    const consultations = await Consultation.find({
      medecinId: req.params.medecinId,
    });

    console.log(`✅ [GET BY MEDECIN] ${consultations.length} consultations trouvées.`);

    res.json(consultations);
  } catch (err) {
    console.error("❌ [GET BY MEDECIN] Erreur :", err.message);
    res.status(500).json({ message: err.message });
  }
};
