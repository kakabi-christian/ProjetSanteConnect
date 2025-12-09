const express = require("express");
const router = express.Router();
const patientController = require("../controllers/patientController");
const authenticateToken = require("../middleware/auth");

// Ajouter un patient
router.post("/", authenticateToken, patientController.createPatient);

// Lister tous les patients
router.get("/", authenticateToken, patientController.getAllPatients);

// Récupérer un patient par ID
router.get("/:id", authenticateToken, patientController.getPatientById);

// Récupérer un patient par userId
router.get("/user/:userId", authenticateToken, patientController.getPatientByUserId);

// Mettre à jour un patient
router.put("/:id", authenticateToken, patientController.updatePatient);

module.exports = router;
