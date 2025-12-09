const express = require("express");
const router = express.Router();
const medecinController = require("../controllers/medecinController");
const authenticateToken = require("../middleware/auth");

// Ajouter un médecin (protégé)
router.post("/", authenticateToken, medecinController.createMedecin);

// Lister tous les médecins
router.get("/", medecinController.getAllMedecins);

// Chercher par ID
router.get("/id/:id", medecinController.getMedecinById);

// Chercher par spécialité
router.get("/specialite/:specialite", medecinController.getMedecinsBySpecialite);
// Dans routes/medecinRoutes.js
router.get("/list", medecinController.getMedecinsList);


module.exports = router;
