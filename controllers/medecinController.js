const Medecin = require("../models/Medecin");
const User = require("../models/User");

// Ajouter un médecin
exports.createMedecin = async (req, res) => {
  try {
    const { userId, specialite, bureau } = req.body;

    // Vérifier que le user existe et a le rôle MEDECIN
    const user = await User.findOne({ id: userId });
    if (!user) return res.status(400).json({ message: "Utilisateur non trouvé" });
    if (user.role !== "MEDECIN") return res.status(400).json({ message: "Le rôle doit être MEDECIN" });

    const medecin = await Medecin.create({ userId, specialite, bureau });
    res.status(201).json({ message: "Médecin créé avec succès", medecin });
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
};

// Lister tous les médecins
exports.getAllMedecins = async (req, res) => {
  try {
    const medecins = await Medecin.find().populate("userId");
    res.json(medecins);
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
};

// Chercher un médecin par ID
exports.getMedecinById = async (req, res) => {
  try {
    const medecin = await Medecin.findOne({ id: req.params.id }).populate("userId");
    if (!medecin) return res.status(404).json({ message: "Médecin non trouvé" });
    res.json(medecin);
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
};

// Chercher des médecins par spécialité
exports.getMedecinsBySpecialite = async (req, res) => {
  try {
    const medecins = await Medecin.find({ specialite: req.params.specialite }).populate("userId");
    res.json(medecins);
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
};
// Liste simplifiée de tous les médecins
exports.getMedecinsList = async (req, res) => {
  try {
    // Récupérer tous les médecins avec les infos du user
    const medecins = await Medecin.find()
      .populate("userId", "nom prenom email role") // ne récupère que ces champs
      .select("specialite bureau"); // champs de Medecin à afficher

    res.json(medecins);
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
};
