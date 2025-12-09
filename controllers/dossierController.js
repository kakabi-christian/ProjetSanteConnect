// controllers/dossierController.js

const mongoose = require("mongoose");
const DossierMedical = require("../models/DossierMedical");
const User = require("../models/User");

// =========================
// 🔥 CRÉER UN DOSSIER
// =========================
exports.createDossier = async (req, res) => {
  try {
    console.log("📥 [CREATE DOSSIER] Requête reçue :", req.body);

    const { patientId, allergies, medications, vitalSigns, doctorNotes } = req.body;

    if (!patientId) {
      return res.status(400).json({ message: "patientId requis" });
    }

    console.log("📥 [CREATE DOSSIER] patientId reçu:", patientId);

    // ⚡ NOUVEAU : On utilise directement l'UUID du patient
    // Plus besoin de chercher dans la table Patient
    const dossier = await DossierMedical.create({
      patientId: patientId, // UUID du user/patient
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

// =========================
// 🔥 LISTER TOUS LES DOSSIERS
// =========================
exports.getAllDossiers = async (req, res) => {
  try {
    console.log("📥 [GET ALL DOSSIERS] Récupération des dossiers...");
    const dossiers = await DossierMedical.find();
    console.log(`✅ [GET ALL DOSSIERS] ${dossiers.length} dossiers trouvés.`);
    res.json(dossiers);
  } catch (err) {
    console.error("❌ [GET ALL DOSSIERS] Erreur :", err.message);
    res.status(500).json({ message: err.message });
  }
};

// =========================
// 🔥 LISTER LES DOSSIERS D'UN PATIENT
// =========================
exports.getDossiersByPatient = async (req, res) => {
  try {
    const userId = req.params.userId; // UUID du user/patient
    
    console.log("📥 [GET DOSSIERS BY PATIENT] userId reçu:", userId);

    if (!userId) {
      return res.status(400).json({ message: "userId manquant dans les paramètres" });
    }

    // Cherche directement avec l'UUID
    const dossiers = await DossierMedical.find({ patientId: userId });
    
    console.log(`✅ [GET DOSSIERS BY PATIENT] ${dossiers.length} dossiers trouvés`);
    res.json(dossiers);
    
  } catch (err) {
    console.error("❌ [GET DOSSIERS BY PATIENT] Erreur:", err.message);
    res.status(500).json({ message: err.message });
  }
};

// =========================
// 🔥 METTRE À JOUR UN DOSSIER
// =========================
exports.updateDossier = async (req, res) => {
  try {
    const dossierId = req.params.id;
    console.log("📥 [UPDATE DOSSIER] ID :", dossierId);
    console.log("📥 [UPDATE DOSSIER] Données reçues :", req.body);

    const updated = await DossierMedical.findOneAndUpdate(
      { id: dossierId }, // Utilise le champ 'id' (UUID) au lieu de _id
      req.body,
      { new: true }
    );

    if (!updated) {
      return res.status(404).json({ message: "Dossier non trouvé" });
    }

    console.log("✅ [UPDATE DOSSIER] Dossier mis à jour :", updated);
    res.json({ message: "Dossier mis à jour", updated });
  } catch (err) {
    console.error("❌ [UPDATE DOSSIER] Erreur :", err.message);
    res.status(500).json({ message: err.message });
  }
};

// =========================
// 🔥 SUPPRIMER UN DOSSIER
// =========================
exports.deleteDossier = async (req, res) => {
  try {
    const dossierId = req.params.id;
    console.log("📥 [DELETE DOSSIER] ID :", dossierId);

    const deleted = await DossierMedical.findOneAndDelete({ id: dossierId });

    if (!deleted) {
      return res.status(404).json({ message: "Dossier non trouvé" });
    }

    console.log("⚠️ [DELETE DOSSIER] Dossier supprimé :", deleted);
    res.json({ message: "Dossier supprimé", deleted });
  } catch (err) {
    console.error("❌ [DELETE DOSSIER] Erreur :", err.message);
    res.status(500).json({ message: err.message });
  }
};