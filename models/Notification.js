const mongoose = require("mongoose");
const { v4: uuidv4 } = require("uuid");

// Enum pour le type de notification
const NotificationType = {
  INFO: "INFO",
  ALERT: "ALERT",
  SUCCESS: "SUCCESS",
};

const NotificationSchema = new mongoose.Schema({
  id: {
    type: String,
    default: uuidv4,
    unique: true
  },

  // userId doit correspondre au _id du User
  userId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: "User",
    required: true
  },

  title: {
    type: String,
    required: true
  },

  message: {
    type: String,
    required: true
  },

  type: {
    type: String,
    enum: Object.values(NotificationType),
    default: NotificationType.INFO
  },

  read: {
    type: Boolean,
    default: false
  }
}, { timestamps: true });

// Index pour éviter les doublons si nécessaire (optionnel)
// NotificationSchema.index({ userId: 1, title: 1, createdAt: 1 }, { unique: true });

module.exports = {
  Notification: mongoose.model("Notification", NotificationSchema),
  NotificationType
};
