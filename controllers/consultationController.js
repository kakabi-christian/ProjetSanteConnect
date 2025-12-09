const Consultation = require("../models/Consultation");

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

    res.status(201).json({ message: "Consultation ajoutée avec succès", consultation });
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
    // ⚡ Récupérer le patientId depuis le token
    const patientId = req.user.id; 
    console.log("📥 [GET BY PATIENT] ID patient (depuis token) :", patientId);

    const consultations = await Consultation.find({ patientId });

    console.log(`✅ [GET BY PATIENT] ${consultations.length} consultations trouvées.`);

    res.json(consultations);
  } catch (err) {
    console.error("❌ [GET BY PATIENT] Erreur :", err.message);
    res.status(500).json({ message: err.message });
  }
};

// Lister les consultations d’un médecin
exports.getConsultationsByMedecin = async (req, res) => {
  try {
    console.log("📥 [GET BY MEDECIN] ID médecin :", req.params.medecinId);

    const consultations = await Consultation.find({ medecinId: req.params.medecinId });

    console.log(`✅ [GET BY MEDECIN] ${consultations.length} consultations trouvées.`);

    res.json(consultations);
  } catch (err) {
    console.error("❌ [GET BY MEDECIN] Erreur :", err.message);
    res.status(500).json({ message: err.message });
  }
};
