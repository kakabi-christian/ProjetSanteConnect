const router = require("express").Router();
const profileController = require("../controllers/profileController");
const authMiddleware = require("../middleware/auth"); // middleware JWT

router.get("/", authMiddleware, profileController.getProfile);
router.put("/", authMiddleware, profileController.updateProfile);
router.put("/password", authMiddleware, profileController.changePassword);

module.exports = router;
