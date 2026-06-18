const express = require("express");
const router = express.Router();

const Medication =
require("./medication.model");




router.get("/:patientId", async (req, res) => {
  try {
    const medications = await Medication.find({
      patientId: req.params.patientId,
    });

    const monthlyData = Array(12).fill(0);

    medications.forEach((med) => {
      const month =
        new Date(med.createdAt).getMonth();

      monthlyData[month]++;
    });

    res.json({
      total: medications.length,

      monthly: monthlyData,
    });
  } catch (e) {
    res.status(500).json({
      message: e.message,
    });
  }
});

module.exports = router;