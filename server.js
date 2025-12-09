const express = require("express");
const mongoose = require("mongoose");
const bodyParser = require("body-parser");
const cors = require("cors");
require("dotenv").config();

// Import des routes
const authRoutes = require("./routes/authRoutes");
const patientRoutes = require("./routes/patientRoutes");
const medecinRoutes = require("./routes/medecinRoutes");
const dossierRoutes = require("./routes/dossierRoutes");
const rendezvousRoutes = require("./routes/rendezvousRoutes");
const consultationRoutes = require("./routes/consultationRoutes");
const profileRoutes = require("./routes/consultationRoutes");
const notificationRoutes = require("./routes/notificationRoutes");

const app = express();

// Middleware
app.use(cors());
app.use(bodyParser.json());

// Connexion à MongoDB (mise à jour)
mongoose.connect(process.env.MONGO_URL)
  .then(() => console.log("MongoDB connecté avec succès ✔"))
  .catch(err => console.error("Erreur de connexion MongoDB ❌", err));

// Routes API
app.use("/api/auth", authRoutes);
app.use("/api/patients", patientRoutes);
app.use("/api/medecins", medecinRoutes);
app.use("/api/dossiers", dossierRoutes);
app.use("/api/rendezvous", rendezvousRoutes);
app.use("/api/consultations", consultationRoutes);
app.use("/api/profile", profileRoutes);
app.use("/api/notifications", notificationRoutes);


// Route par défaut
app.get("/", (req, res) => {
  res.send("Bienvenue sur l'API SantéConnect 🏥");
});

// Lancement du serveur
const PORT = process.env.PORT || 5000;
app.listen(PORT, () => {
  console.log(`Serveur lancé sur le port ${PORT} 🚀`);
});

//  nodemon server.js 
