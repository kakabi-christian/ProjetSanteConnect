const { Notification, NotificationType } = require("../models/Notification");
const User = require("../models/User");
const Rendezvous = require("../models/Rendezvous");

// Créer une notification (utilisé par exemple quand le médecin met à jour un rendez-vous)
exports.createNotification = async (req, res) => {
  try {
    const { userId, title, message, type } = req.body;

    const notification = await Notification.create({
      userId,
      title,
      message,
      type: type || NotificationType.INFO,
    });

    res.status(201).json({ message: "Notification créée", notification });
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
};

// Récupérer toutes les notifications d’un utilisateur
exports.getNotificationsByUser = async (req, res) => {
  try {
    const notifications = await Notification.find({ userId: req.params.userId }).sort({ createdAt: -1 });
    res.json(notifications);
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
};

// Marquer une notification comme lue
exports.markAsRead = async (req, res) => {
  try {
    const notification = await Notification.findByIdAndUpdate(
      req.params.id,
      { read: true },
      { new: true }
    );

    if (!notification) return res.status(404).json({ message: "Notification non trouvée" });

    res.json({ message: "Notification marquée comme lue", notification });
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
};

// Créer une notification automatique lors de la mise à jour d’un rendez-vous
exports.notifyRendezvousUpdate = async (rendezvous) => {
  try {
    const userId = rendezvous.userId; // Patient concerné
    const title = "Mise à jour de votre rendez-vous";
    const message = `Le statut de votre rendez-vous du ${rendezvous.date} a été mis à jour : ${rendezvous.status}`;

    await Notification.create({
      userId,
      title,
      message,
      type: NotificationType.INFO,
    });
  } catch (err) {
    console.error("Erreur création notification rendez-vous:", err.message);
  }
};
