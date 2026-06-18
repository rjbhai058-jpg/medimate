const express = require("express");
const router = express.Router();
const generateMedicationLogs =
  require("./generateMedicationLogs");
const MedicationLog =
  require("./medicationLog.model");
const Medication = require("./medication.model");

router.post("/add", async (req, res) => {
  try {
    const medication = await Medication.create(
      req.body
    );
    await generateMedicationLogs(
  medication
);

    res.status(201).json(medication);
  } catch (error) {
    res.status(500).json({
      message: error.message,
    });
  }
});

router.get("/:patientId", async (req, res) => {
  try {
    const medications =
      await Medication.find({
        patientId: req.params.patientId,
        isActive: true,
      });

    res.json(medications);
  } catch (error) {
    res.status(500).json({
      message: error.message,
    });
  }
});


router.get(
  "/patient/:patientId",
  async (req, res) => {
    try {
      const today =
        new Date();

      today.setHours(
        0,
        0,
        0,
        0
      );

      const tomorrow =
        new Date(today);

      tomorrow.setDate(
        tomorrow.getDate() + 1
      );

      const logs =
        await MedicationLog.find({
          patientId:
            req.params.patientId,

          scheduledDate: {
            $gte: today,
            $lt: tomorrow,
          },
        }).populate(
          "medicationId"
        );

      res.json(logs);
    } catch (e) {
      res.status(500).json({
        message: e.message,
      });
    }
  }
);
router.post(
  "/log/:logId/take",
  async (req, res) => {
    try {
      const log =
        await MedicationLog.findByIdAndUpdate(
          req.params.logId,
          {
            status: "taken",
            takenAt: new Date(),
          },
          {
            new: true,
          }
        );

      res.json(log);
    } catch (e) {
      res.status(500).json({
        message: e.message,
      });
    }
  }
);

module.exports = router;