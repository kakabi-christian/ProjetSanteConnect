const mongoose = require("mongoose");
const { v4: uuidv4 } = require("uuid");

const ConsultationSchema = new mongoose.Schema(
  {
    id: {
      type: String,
      default: uuidv4,
      unique: true,
    },

    // Relations en UUID string
    patientId: {
      type: String,  // 🔥 UUID string
      required: true,
    },

    medecinId: {
      type: String,  // 🔥 UUID string
      required: true,
    },

    motif: {
      type: String,
      required: true,
    },

    diagnostic: {
      type: String,
      required: true,
    },

    traitement: {
      type: String,
      default: "",
    },

    vitalSigns: {
      bloodPressure: { type: String, default: "" },
      heartRate: { type: Number, default: 0 },
      bloodSugar: { type: Number, default: 0 },
    },
  },
  { timestamps: true }
);

module.exports = mongoose.model("Consultation", ConsultationSchema);
