const mongoose = require("mongoose");
const { v4: uuidv4 } = require("uuid");

const DossierSchema = new mongoose.Schema(
  {
    id: {
      type: String,
      default: uuidv4,
      unique: true,
    },

    // Relation avec Patient en UUID string
    patientId: {
      type: String, // ⚡ remplacer ObjectId par String
      required: true,
    },

    allergies: {
      type: [String],
      default: [],
    },

    medications: [
      {
        name: { type: String, required: true },
        dose: { type: String, required: true },
        frequency: { type: String, required: true },
      },
    ],

    vitalSigns: {
      bloodPressure: { type: String, default: "" }, 
      heartRate: { type: Number, default: 0 },
      bloodSugar: { type: Number, default: 0 },
    },

    doctorNotes: {
      type: String,
      default: "",
    },
  },
  { timestamps: true }
);

module.exports = mongoose.model("DossierMedical", DossierSchema);
