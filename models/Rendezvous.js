const mongoose = require("mongoose");
const { v4: uuidv4 } = require("uuid");

const RendezvousSchema = new mongoose.Schema({
  id: {
    type: String,
    default: uuidv4,
    unique: true
  },

  // Relations avec Patient et Medecin (UUID string)
  patientId: {
    type: String, // ⚡ changer ObjectId en String
    required: true
  },

  medecinId: {
    type: String, // ⚡ changer ObjectId en String
    required: true
  },

  date: {
    type: Date,
    required: true
  },

  status: {
    type: String,
    enum: ["PENDING", "CONFIRMED", "CANCELLED", "DONE"],
    default: "PENDING"
  },

  notes: {
    type: String,
    default: ""
  }

}, { timestamps: true });

module.exports = mongoose.model("Rendezvous", RendezvousSchema);
