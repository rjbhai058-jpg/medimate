require("dotenv").config();

const express = require("express");
const cors = require("cors");

const connectDB = require("./db");

const app = express();

const authRoutes = require("./auth.routes");
const userRoutes =
require("./user.routes");


const profileRoutes =
require("./profile.routes");


const medicationRoutes = require(
  "./medication.routes"
);
connectDB();
require("./guardianCleanup");
require("./medicationLogCleanup");
require("./guardianCleanup");

app.use(cors());
app.use(express.json());
app.use(
  "/profile-stats",
  profileRoutes
);

app.use("/api/auth", authRoutes);
app.use("/users", userRoutes);
app.use(  "/api/medications", medicationRoutes);
app.get("/", (req, res) => {
  res.send("MediMate API Running");
});

app.listen(process.env.PORT, () => {
  console.log(
    `Server running on port ${process.env.PORT}`
  );
});