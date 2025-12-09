const Patient = require("../models/Patient");
const User = require("../models/User");

// Ajouter un patient
exports.createPatient = async (req, res) => {
  try {
    const { userId, poids, taille, groupeSanguin } = req.body;

    // Vérifier que l'utilisateur existe et a le rôle PATIENT
    const user = await User.findOne({ id: userId });
    if (!user) return res.status(400).json({ message: "Utilisateur non trouvé" });
    if (user.role !== "PATIENT") return res.status(400).json({ message: "Le rôle doit être PATIENT" });

    const patient = await Patient.create({ userId, poids, taille, groupeSanguin });
    res.status(201).json({ message: "Patient créé avec succès", patient });
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
};

// Lister tous les patients
exports.getAllPatients = async (req, res) => {
  try {
    const patients = await Patient.find().populate("userId", "nom prenom email role");
    res.json(patients);
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
};

// Récupérer un patient par ID
exports.getPatientById = async (req, res) => {
  try {
    const patient = await Patient.findOne({ id: req.params.id }).populate("userId", "nom prenom email");
    if (!patient) return res.status(404).json({ message: "Patient non trouvé" });
    res.json(patient);
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
};

// Récupérer un patient par userId
exports.getPatientByUserId = async (req, res) => {
  try {
    const patient = await Patient.findOne({ userId: req.params.userId }).populate("userId", "nom prenom email");
    if (!patient) return res.status(404).json({ message: "Patient non trouvé" });
    res.json(patient);
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
};

// Mettre à jour un patient
exports.updatePatient = async (req, res) => {
  try {
    const updated = await Patient.findByIdAndUpdate(req.params.id, req.body, { new: true });
    res.json({ message: "Patient mis à jour", updated });
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
};
