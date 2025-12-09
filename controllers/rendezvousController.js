const Rendezvous = require("../models/Rendezvous");
const Notification = require("../models/Notification");
const User = require("../models/User"); // ⚡ Nécessaire pour chercher les utilisateurs
const mongoose = require("mongoose");
// ----------------------
// Créer un rendez-vous
// ----------------------
exports.createRendezvous = async (req, res) => {
  try {
    console.log("📥 [CREATE RDV] Données reçues :", req.body);

    const { medecinId, date, notes } = req.body;

    // Vérification des champs obligatoires
    if (!medecinId || !date) {
      console.warn("⚠️ [CREATE RDV] Paramètres manquants :", req.body);
      return res.status(400).json({ message: "medecinId et date sont obligatoires" });
    }

    // ⚡ Récupérer le patient depuis le token
    const tokenPatientId = req.user.id;
    console.log("🆔 [CREATE RDV] UUID patient (token):", tokenPatientId);
    
    // 🔍 Chercher l'utilisateur pour obtenir son _id MongoDB
    const patient = await User.findOne({ id: tokenPatientId });
    
    if (!patient) {
      console.warn("⚠️ [CREATE RDV] Patient non trouvé pour id:", tokenPatientId);
      return res.status(404).json({ message: "Patient non trouvé" });
    }

    console.log("✅ [CREATE RDV] Patient trouvé:", patient.email);
    console.log("🔑 [CREATE RDV] MongoDB _id patient:", patient._id.toString());
    console.log("🆔 [CREATE RDV] medecinId reçu:", medecinId);

    // ⚡ Utiliser le _id MongoDB pour la cohérence avec les anciens RDV
    const rendezvous = await Rendezvous.create({
      patientId: patient._id.toString(),
      medecinId,
      date,
      notes
    });

    console.log("✅ [CREATE RDV] Rendez-vous créé avec succès");

    res.status(201).json({ message: "Rendez-vous créé avec succès", rendezvous });
  } catch (err) {
    console.error("❌ [CREATE RDV] Erreur :", err.message);
    res.status(500).json({ message: err.message });
  }
};

// ----------------------
// Lister tous les rendez-vous
// ----------------------
exports.getAllRendezvous = async (req, res) => {
  try {
    console.log("📥 [GET ALL RDV] Récupération des rendez-vous...");

    const rendezvous = await Rendezvous.find();

    console.log(`✅ [GET ALL RDV] ${rendezvous.length} rendez-vous trouvés`);
    rendezvous.forEach((rdv, i) => {
      console.log(`  [${i+1}] patientId: ${rdv.patientId}, medecinId: ${rdv.medecinId}`);
    });
    
    res.json(rendezvous);
  } catch (err) {
    console.error("❌ [GET ALL RDV] Erreur :", err.message);
    res.status(500).json({ message: err.message });
  }
};

// ----------------------
// Lister les rendez-vous d'un patient
// ----------------------
// ----------------------
// Lister les rendez-vous d'un patient
// ----------------------
exports.getRendezvousByPatient = async (req, res) => {
  try {
    const tokenPatientId = req.user.id;
    console.log("📥 [GET RDV BY PATIENT] Patient UUID:", tokenPatientId);

    // Trouver le patient en MongoDB
    const user = await User.findOne({ id: tokenPatientId });
    if (!user) {
      return res.status(404).json({ message: "Utilisateur non trouvé" });
    }

    console.log("✅ [GET RDV BY PATIENT] Patient trouvé:", user.email);

    // Récupérer ses rendez-vous
    const rendezvous = await Rendezvous.find({ patientId: user._id.toString() });
    console.log(`📋 [GET RDV BY PATIENT] ${rendezvous.length} RDV trouvés`);

    // ⚡ Récupérer les infos du médecin pour chaque RDV
    const result = [];

    for (const rdv of rendezvous) {
      console.log(`🔍 [GET RDV BY PATIENT] Recherche médecin - medecinId: ${rdv.medecinId}`);
      
      // ⚡ CORRECTION: Cherche avec _id au lieu de id
      // Essaye d'abord avec le champ 'id' (UUID), puis avec '_id' (MongoDB)
      let medecin = await User.findOne({ id: rdv.medecinId });
      
      // Si pas trouvé, essaye avec _id MongoDB
      if (!medecin && mongoose.Types.ObjectId.isValid(rdv.medecinId)) {
        medecin = await User.findById(rdv.medecinId);
      }

      if (medecin) {
        console.log(`✅ [GET RDV BY PATIENT] Médecin trouvé: ${medecin.prenom} ${medecin.nom}`);
      } else {
        console.warn(`⚠️ [GET RDV BY PATIENT] Médecin non trouvé pour medecinId: ${rdv.medecinId}`);
      }

      result.push({
        ...rdv._doc,
        medecin: medecin
          ? {
              id: medecin.id,
              nom: medecin.nom,
              prenom: medecin.prenom,
              email: medecin.email,
              telephone: medecin.telephone,
              specialite: medecin.specialite,
            }
          : null,
      });
    }

    console.log(`✅ [GET RDV BY PATIENT] ${result.length} RDV avec infos médecins envoyés`);
    res.json(result);

  } catch (err) {
    console.error("❌ [GET RDV BY PATIENT] Erreur:", err.message);
    res.status(500).json({ message: err.message });
  }
};

// ----------------------
// Lister les rendez-vous d'un médecin
// ----------------------
exports.getRendezvousByMedecin = async (req, res) => {
  try {
    const medecinId = req.params.medecinId;
    console.log("📥 [GET RDV BY MEDECIN] ID médecin :", medecinId);
    console.log("🔍 [GET RDV BY MEDECIN] Token user:", JSON.stringify(req.user, null, 2));

    const rendezvous = await Rendezvous.find({ medecinId });

    console.log(`✅ [GET RDV BY MEDECIN] ${rendezvous.length} rendez-vous trouvés pour medecinId=${medecinId}`);
    rendezvous.forEach((rdv, index) => {
      console.log(`  ➤ [${index + 1}] ${rdv.date} avec patientId=${rdv.patientId}, statut=${rdv.status}`);
    });

    res.json(rendezvous);
  } catch (err) {
    console.error("❌ [GET RDV BY MEDECIN] Erreur :", err.message);
    res.status(500).json({ message: err.message });
  }
};

// ----------------------
// Mettre à jour le statut d'un rendez-vous et notifier le patient
// ----------------------
exports.updateRendezvousStatus = async (req, res) => {
  try {
    const rdvId = req.params.id;
    const { status } = req.body;
    console.log("📥 [UPDATE RDV STATUS] ID :", rdvId);
    console.log("📥 [UPDATE RDV STATUS] Statut demandé :", status);
    console.log("🔍 [UPDATE RDV STATUS] Token user:", JSON.stringify(req.user, null, 2));

    const allowedStatus = ["PENDING", "CONFIRMED", "CANCELLED", "DONE"];
    if (!allowedStatus.includes(status)) {
      console.warn("⚠️ [UPDATE RDV STATUS] Statut invalide :", status);
      return res.status(400).json({ message: "Statut invalide" });
    }

    console.log(`🔎 [UPDATE RDV STATUS] Recherche avec: { id: "${rdvId}" }`);
    const updated = await Rendezvous.findOneAndUpdate(
      { id: rdvId },
      { status },
      { new: true }
    );

    if (!updated) {
      console.warn("⚠️ [UPDATE RDV STATUS] Rendez-vous non trouvé pour id=", rdvId);
      return res.status(404).json({ message: "Rendez-vous non trouvé" });
    }

    console.log("✅ [UPDATE RDV STATUS] RDV mis à jour :", JSON.stringify(updated, null, 2));

    if (updated.patientId) {
      console.log("📨 [NOTIFICATION] Création notification pour userId:", updated.patientId);
      const notif = await Notification.create({
        userId: updated.patientId,
        title: "Mise à jour de votre rendez-vous",
        message: `Le statut de votre rendez-vous du ${updated.date.toLocaleString()} a été mis à jour : ${status}`,
        type: "INFO",
        read: false
      });
      console.log("📨 [NOTIFICATION] Notification créée :", JSON.stringify(notif, null, 2));
    }

    res.json({ message: "Statut mis à jour et notification envoyée", updated });

  } catch (err) {
    console.error("❌ [UPDATE RDV STATUS] Erreur :", err.message);
    console.error("❌ [UPDATE RDV STATUS] Stack:", err.stack);
    res.status(500).json({ message: err.message });
  }
};