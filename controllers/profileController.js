const User = require("../models/User");
const bcrypt = require("bcryptjs");

// Récupérer le profil de l'utilisateur connecté
exports.getProfile = async (req, res) => {
  try {
    // req.userId doit être injecté via le middleware d'authentification JWT
    const user = await User.findOne({ id: req.userId }).select("-password");
    if (!user) return res.status(404).json({ message: "Utilisateur non trouvé" });
    res.json(user);
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
};

// Mettre à jour le profil
exports.updateProfile = async (req, res) => {
  try {
    const updates = req.body;
    const user = await User.findByIdAndUpdate(req.userId, updates, { new: true }).select("-password");
    res.json({ message: "Profil mis à jour", user });
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
};

// Changer le mot de passe
exports.changePassword = async (req, res) => {
  try {
    const { oldPassword, newPassword } = req.body;
    const user = await User.findOne({ id: req.userId });
    if (!user) return res.status(404).json({ message: "Utilisateur non trouvé" });

    const isValid = await bcrypt.compare(oldPassword, user.password);
    if (!isValid) return res.status(400).json({ message: "Mot de passe actuel incorrect" });

    user.password = await bcrypt.hash(newPassword, 10);
    await user.save();

    res.json({ message: "Mot de passe changé avec succès" });
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
};
