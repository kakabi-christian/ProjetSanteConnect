const User = require("../models/User");
const Patient = require("../models/Patient"); // pour créer le patient
const Medecin = require("../models/Medecin"); // pour créer le medecin
const bcrypt = require("bcryptjs");
const jwt = require("jsonwebtoken");
require("dotenv").config();

// Inscription
exports.register = async (req, res) => {
  try {
    const { nom, prenom, email, telephone, password, role, sexe } = req.body;
    console.log("💡 Données reçues pour l'inscription:", req.body);

    // Vérifier si l'utilisateur existe déjà
    const existingUser = await User.findOne({ email });
    if (existingUser) {
      console.log("⚠️ Email déjà utilisé:", email);
      return res.status(400).json({ message: "Email déjà utilisé" });
    }

    // Hash du mot de passe
    const hashedPassword = await bcrypt.hash(password, 10);
    console.log("🔑 Mot de passe hashé:", hashedPassword);

    // Création de l'utilisateur
    const user = await User.create({
      nom,
      prenom,
      email,
      telephone,
      password: hashedPassword,
      role,
      sexe
    });
    console.log("✅ Utilisateur créé:", user);

    // Création automatique du patient si role = PATIENT
    if (role.toUpperCase() === "PATIENT") {
      try {
        const patient = await Patient.create({
          userId: user._id, // ObjectId pour la relation
          poids: null,
          taille: null,
          groupeSanguin: null
        });
        console.log("🩺 Patient créé automatiquement:", patient);
      } catch (err) {
        console.error("❌ Erreur création patient:", err.message);
      }
    }

    // Création automatique du medecin si role = MEDECIN
    if (role.toUpperCase() === "MEDECIN") {
      try {
        const medecin = await Medecin.create({
          userId: user._id, // ObjectId pour la relation
          specialite: null,   // à compléter selon ton modèle
          cabinet: null       // à compléter selon ton modèle
        });
        console.log("💉 Medecin créé automatiquement:", medecin);
      } catch (err) {
        console.error("❌ Erreur création medecin:", err.message);
      }
    }

    res.status(201).json({
      message: "Utilisateur créé avec succès",
      user
    });
  } catch (err) {
    console.error("❌ Erreur inscription:", err.message);
    res.status(500).json({ message: err.message });
  }
};

// Connexion
exports.login = async (req, res) => {
  try {
    const { email, password } = req.body;
    console.log("💡 Tentative de login pour:", email);

    // Vérifier si l'utilisateur existe
    const user = await User.findOne({ email });
    if (!user) {
      console.log("⚠️ Utilisateur non trouvé:", email);
      return res.status(400).json({ message: "Utilisateur non trouvé" });
    }

    // Vérifier le mot de passe
    const validPassword = await bcrypt.compare(password, user.password);
    if (!validPassword) {
      console.log("⚠️ Mot de passe incorrect pour:", email);
      return res.status(400).json({ message: "Mot de passe incorrect" });
    }

    // Déterminer l'ID à mettre dans le token
    // Si c'est un patient, utiliser UUID (user.id), sinon MongoDB _id
    const tokenId = user.role.toUpperCase() === "PATIENT" ? user.id : user._id;

    // Générer le token JWT
    const token = jwt.sign(
      {
        id: tokenId,     // UUID pour patient, _id pour admin/médecin
        email: user.email,
        role: user.role,
      },
      process.env.JWT_SECRET,
      { expiresIn: "1d" }
    );
    console.log("🔑 Token généré pour:", email);

    // Préparer les données à renvoyer sans le mot de passe
    const { password: _, ...userData } = user.toObject();

    res.json({ message: "Connexion réussie", token, user: userData });
  } catch (err) {
    console.error("❌ Erreur login:", err.message);
    res.status(500).json({ message: err.message });
  }
};
