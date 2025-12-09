const mongoose = require("mongoose");
const { v4: uuidv4 } = require("uuid");

const MedecinSchema = new mongoose.Schema({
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

  specialite: {
    type: String,
    default: "" 
  },

  bureau: {
    type: String,
    default: ""
  }

}, { timestamps: true });

module.exports = mongoose.model("Medecin", MedecinSchema);
