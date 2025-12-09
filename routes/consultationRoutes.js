const express = require("express");
const router = express.Router();
const consultationController = require("../controllers/consultationController");
const authenticateToken = require("../middleware/auth");

// Ajouter une consultation
router.post("/", authenticateToken, consultationController.createConsultation);

// Lister toutes les consultations
router.get("/", authenticateToken, consultationController.getAllConsultations);

// Lister consultations d’un patient
router.get("/patient/:patientId", authenticateToken, consultationController.getConsultationsByPatient);

// Lister consultations d’un médecin
router.get("/medecin/:medecinId", authenticateToken, consultationController.getConsultationsByMedecin);

module.exports = router;
