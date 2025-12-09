const express = require("express");
const router = express.Router();
const dossierController = require("../controllers/dossierController");
const authenticateToken = require("../middleware/auth");

// Ajouter un dossier
router.post("/", authenticateToken, dossierController.createDossier);

// Lister tous les dossiers
router.get("/", authenticateToken, dossierController.getAllDossiers);

// Lister dossiers d’un patient
router.get("/patient/:patientId", authenticateToken, dossierController.getDossiersByPatient);

// Mettre à jour un dossier
router.put("/:id", authenticateToken, dossierController.updateDossier);

module.exports = router;
