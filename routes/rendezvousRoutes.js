const express = require("express");
const router = express.Router();
const rendezvousController = require("../controllers/rendezvousController");
const authenticateToken = require("../middleware/auth");

// Créer un rendez-vous
router.post("/", authenticateToken, rendezvousController.createRendezvous);

// Lister tous les rendez-vous
router.get("/", authenticateToken, rendezvousController.getAllRendezvous);

// Lister rendez-vous d’un patient
router.get("/patient/:patientId", authenticateToken, rendezvousController.getRendezvousByPatient);

// Lister rendez-vous d’un médecin
router.get("/medecin/:medecinId", authenticateToken, rendezvousController.getRendezvousByMedecin);

// Mettre à jour le statut
router.put("/:id/status", authenticateToken, rendezvousController.updateRendezvousStatus);

module.exports = router;
