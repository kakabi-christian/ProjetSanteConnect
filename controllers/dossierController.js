const mongoose = require("mongoose");
const DossierMedical = require("../models/DossierMedical");

// Ajouter un dossier médical
exports.createDossier = async (req, res) => {
  try {
    console.log("📥 [CREATE DOSSIER] Requête reçue :", req.body);

    const { patientId, allergies, medications, vitalSigns, doctorNotes } = req.body;

    const dossier = await DossierMedical.create({
      patientId: new mongoose.Types.ObjectId(patientId),  // 🔥 Correction IMPORTANTE
      allergies,
      medications,
      vitalSigns,
      doctorNotes
    });

    console.log("✅ [CREATE DOSSIER] Nouveau dossier créé :", dossier);

    res.status(201).json({ message: "Dossier médical créé avec succès", dossier });
  } catch (err) {
    console.error("❌ [CREATE DOSSIER] Erreur :", err.message);
    res.status(500).json({ message: err.message });
  }
};

// Lister tous les dossiers
exports.getAllDossiers = async (req, res) => {
  try {
    console.log("📥 [GET ALL DOSSIERS] Récupération des dossiers...");

    const dossiers = await DossierMedical.find()
      .populate("patientId", "nom prenom");

    console.log(`✅ [GET ALL DOSSIERS] ${dossiers.length} dossiers trouvés.`);

    res.json(dossiers);
  } catch (err) {
    console.error("❌ [GET ALL DOSSIERS] Erreur :", err.message);
    res.status(500).json({ message: err.message });
  }
};

// Lister les dossiers d’un patient
exports.getDossiersByPatient = async (req, res) => {
  try {
    console.log("📥 [GET DOSSIERS BY PATIENT] ID patient :", req.params.patientId);

    const patientId = new mongoose.Types.ObjectId(req.params.patientId); // 🔥 Correction

    const dossiers = await DossierMedical.find({ patientId });

    console.log(`✅ [GET DOSSIERS BY PATIENT] ${dossiers.length} dossiers trouvés.`);

    res.json(dossiers);
  } catch (err) {
    console.error("❌ [GET DOSSIERS BY PATIENT] Erreur :", err.message);
    res.status(500).json({ message: err.message });
  }
};

// Mettre à jour un dossier médical
exports.updateDossier = async (req, res) => {
  try {
    console.log("📥 [UPDATE DOSSIER] ID :", req.params.id);
    console.log("📥 [UPDATE DOSSIER] Données reçues :", req.body);

    // Si patientId arrive en string, on le convertit aussi
    if (req.body.patientId) {
      req.body.patientId = new mongoose.Types.ObjectId(req.body.patientId);
    }

    const updated = await DossierMedical.findByIdAndUpdate(
      req.params.id,
      req.body,
      { new: true }
    );

    console.log("✅ [UPDATE DOSSIER] Dossier mis à jour :", updated);

    res.json({ message: "Dossier mis à jour", updated });
  } catch (err) {
    console.error("❌ [UPDATE DOSSIER] Erreur :", err.message);
    res.status(500).json({ message: err.message });
  }
};

// Supprimer un dossier médical
exports.deleteDossier = async (req, res) => {
  try {
    console.log("📥 [DELETE DOSSIER] ID :", req.params.id);

    const deleted = await DossierMedical.findByIdAndDelete(req.params.id);

    console.log("⚠️ [DELETE DOSSIER] Dossier supprimé :", deleted);

    res.json({ message: "Dossier supprimé", deleted });
  } catch (err) {
    console.error("❌ [DELETE DOSSIER] Erreur :", err.message);
    res.status(500).json({ message: err.message });
  }
};
