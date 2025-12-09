const express = require("express");
const router = express.Router();
const notificationController = require("../controllers/notificationController");
const authenticateToken = require("../middleware/auth");

// Créer une notification (par exemple réservé à l’admin ou médecin)
router.post("/", authenticateToken, notificationController.createNotification);

// Récupérer toutes les notifications d’un utilisateur (authentifié)
router.get("/user/:userId", authenticateToken, notificationController.getNotificationsByUser);

// Marquer une notification comme lue
router.patch("/:id/read", authenticateToken, notificationController.markAsRead);

module.exports = router;
