const mongoose = require("mongoose");
const { v4: uuidv4 } = require("uuid");

const UserSchema = new mongoose.Schema(
  {
    id: {
      type: String,
      default: uuidv4,   // UUID automatique
      unique: true
    },

    nom: {
      type: String,
      required: true,
      trim: true
    },

    prenom: {
      type: String,
      required: true,
      trim: true
    },

    email: {
      type: String,
      required: true,
      unique: true,
      lowercase: true
    },

    telephone: {
      type: String,
      required: true
    },

    password: {
      type: String,
      required: true
    },

    role: {
      type: String,
      enum: ["ADMIN", "MEDECIN", "PATIENT"],
      default: "PATIENT"
    },

    sexe: {
      type: String,
      enum: ["Masculin", "Feminin"],
      required: true
    }
  },
  { timestamps: true }
);

// Empêcher Mongoose de générer _id en ObjectId
// UserSchema.set('id', false);

module.exports = mongoose.model("User", UserSchema);
