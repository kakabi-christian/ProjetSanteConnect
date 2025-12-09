const Rendezvous = require("../models/Rendezvous");
const Notification = require("../models/Notification");

// Créer un rendez-vous
exports.createRendezvous = async (req, res) => {
  try {
    console.log("📥 [CREATE RDV] Données reçues :", req.body);

    const { patientId, medecinId, date, notes } = req.body;

    const rendezvous = await Rendezvous.create({
      patientId, // UUID string
      medecinId, // UUID string
      date,
      notes
    });

    console.log("✅ [CREATE RDV] Rendez-vous créé :", rendezvous);

    res.status(201).json({ message: "Rendez-vous créé avec succès", rendezvous });
  } catch (err) {
    console.error("❌ [CREATE RDV] Erreur :", err.message);
    res.status(500).json({ message: err.message });
  }
};

// Lister tous les rendez-vous
exports.getAllRendezvous = async (req, res) => {
  try {
    console.log("📥 [GET ALL RDV] Récupération des rendez-vous...");

    const rendezvous = await Rendezvous.find();

    console.log(`✅ [GET ALL RDV] ${rendezvous.length} rendez-vous trouvés`);

    res.json(rendezvous);
  } catch (err) {
    console.error("❌ [GET ALL RDV] Erreur :", err.message);
    res.status(500).json({ message: err.message });
  }
};

// Lister les rendez-vous d’un patient
exports.getRendezvousByPatient = async (req, res) => {
  try {
    console.log("📥 [GET RDV BY PATIENT] ID patient :", req.params.patientId);

    const rendezvous = await Rendezvous.find({ patientId: req.params.patientId });

    console.log(`✅ [GET RDV BY PATIENT] ${rendezvous.length} rendez-vous trouvés`);

    res.json(rendezvous);
  } catch (err) {
    console.error("❌ [GET RDV BY PATIENT] Erreur :", err.message);
    res.status(500).json({ message: err.message });
  }
};

// Lister les rendez-vous d’un médecin
exports.getRendezvousByMedecin = async (req, res) => {
  try {
    console.log("📥 [GET RDV BY MEDECIN] ID médecin :", req.params.medecinId);

    const rendezvous = await Rendezvous.find({ medecinId: req.params.medecinId });

    console.log(`✅ [GET RDV BY MEDECIN] ${rendezvous.length} rendez-vous trouvés`);

    res.json(rendezvous);
  } catch (err) {
    console.error("❌ [GET RDV BY MEDECIN] Erreur :", err.message);
    res.status(500).json({ message: err.message });
  }
};

// Mettre à jour le statut d’un rendez-vous et notifier le patient
exports.updateRendezvousStatus = async (req, res) => {
  try {
    console.log("📥 [UPDATE RDV STATUS] ID :", req.params.id);
    console.log("📥 [UPDATE RDV STATUS] Data :", req.body);

    const { status } = req.body;
    const allowedStatus = ["PENDING", "CONFIRMED", "CANCELLED", "DONE"];

    if (!allowedStatus.includes(status)) {
      console.warn("⚠️ [UPDATE RDV STATUS] Statut invalide :", status);
      return res.status(400).json({ message: "Statut invalide" });
    }

    // Mettre à jour le rendez-vous
    const updated = await Rendezvous.findOneAndUpdate(
      { id: req.params.id }, // ⚡ utiliser l'UUID string
      { status },
      { new: true }
    );

    if (!updated) {
      console.warn("⚠️ [UPDATE RDV STATUS] Rendez-vous non trouvé");
      return res.status(404).json({ message: "Rendez-vous non trouvé" });
    }

    console.log("✅ [UPDATE RDV STATUS] RDV mis à jour :", updated);

    // Créer la notification
    if (updated.patientId) {
      await Notification.create({
        userId: updated.patientId,
        title: "Mise à jour de votre rendez-vous",
        message: `Le statut de votre rendez-vous du ${updated.date.toLocaleString()} a été mis à jour : ${status}`,
        type: "INFO",
        read: false
      });

      console.log("📨 [NOTIFICATION] Notification envoyée au patient :", updated.patientId);
    }

    res.json({ message: "Statut mis à jour et notification envoyée", updated });

  } catch (err) {
    console.error("❌ [UPDATE RDV STATUS] Erreur :", err.message);
    res.status(500).json({ message: err.message });
  }
};
