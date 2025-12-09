const mongoose = require("mongoose");
const { v4: uuidv4 } = require("uuid");

const PatientSchema = new mongoose.Schema({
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

  poids: { 
    type: Number, 
    default: null 
  },
  taille: { 
    type: Number, 
    default: null 
  },
  groupeSanguin: { 
    type: String, 
    default: null 
  }
}, { timestamps: true });

// Index unique pour éviter les doublons de patient par utilisateur
PatientSchema.index({ userId: 1 }, { unique: true });

module.exports = mongoose.model("Patient", PatientSchema);
