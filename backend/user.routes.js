const express = require("express");
const bcrypt = require("bcryptjs");
const router = express.Router();

const User = require("./user.model");

router.get("/:id", async (req, res) => {
  try {
    const user = await User.findById(
      req.params.id
    ).select("-password");

    if (!user) {
      return res.status(404).json({
        message: "User not found",
      });
    }

    res.json(user);
  } catch (err) {
    res.status(500).json({
      message: err.message,
    });
  }
});

router.get(
  "/guardian/:guardianId/medications",
  async (req, res) => {
    try {
      const guardian =
        await User.findById(
          req.params.guardianId
        ).populate(
          "guardianInfo.dependents"
        );

      const result = [];

      for (const patient of guardian.guardianInfo.dependents) {
        const medications =
  await MedicationLog.find({
    patientId: patient._id,
  })
    .populate("medicationId")
    .sort({
      scheduledDate: -1,
    });

        result.push({
          patientId: patient._id,
          patientName:
            `${patient.firstName} ${patient.lastName}`,
          medications,
        });
      }

      res.json(result);
    } catch (e) {
      res.status(500).json({
        message: e.message,
      });
    }
  }
);

router.put(
  "/:id/add-condition",
  async (req, res) => {
    try {
      const { condition } = req.body;

      const user =
        await User.findByIdAndUpdate(
          req.params.id,
          {
            $addToSet: {
              "patientInfo.conditions":
                condition,
            },
          },
          { new: true }
        );

      res.json(user);
    } catch (err) {
      res.status(500).json({
        message: err.message,
      });
    }
  }
);

router.post("/guardian/add-patient", async (req, res) => {
  try {
    const { guardianId, patientId } = req.body;

    const patient = await User.findById(patientId);

    if (!patient || patient.role !== "patient") {
      return res.status(404).json({
        message: "Patient not found",
      });
    }

    const guardian = await User.findByIdAndUpdate(
      guardianId,
      {
        $addToSet: {
          "guardianInfo.dependents": patientId,
        },
      },
      { new: true }
    );

    res.json(guardian);
  } catch (err) {
    res.status(500).json({
      message: err.message,
    });
  }
});

router.get(
  "/guardian/:guardianId/patients",
  async (req, res) => {
    try {
      const guardian =
        await User.findById(
          req.params.guardianId
        )
          .populate(
            "guardianInfo.dependents",
            "-password"
          )
          .populate(
            "guardianInfo.pendingRemoval.patientId",
            "-password"
          );

      const patients =
        guardian.guardianInfo.dependents.map(
          (patient) => {
            const pending =
              guardian.guardianInfo.pendingRemoval.find(
                (p) =>
                  p.patientId &&
                  p.patientId._id.toString() ===
                    patient._id.toString()
              );

            return {
              ...patient.toObject(),

              scheduledForRemoval:
                !!pending,

              removeAt:
                pending?.removeAt || null,
            };
          }
        );

      res.json(patients);
    } catch (e) {
      res.status(500).json({
        message: e.message,
      });
    }
  }
);



router.post(
  "/guardian/remove-patient",
  async (req, res) => {
    try {
      const { guardianId, patientId } =
        req.body;

      const removalDate = new Date(
        Date.now() +
          3 * 24 * 60 * 60 * 1000
      );

      await User.findByIdAndUpdate(
        guardianId,
        {
          $push: {
            "guardianInfo.pendingRemoval":
              {
                patientId,
                removeAt: removalDate,
              },
          },
        }
      );

      res.json({
        message:
          "Patient scheduled for removal",
      });
    } catch (err) {
      res.status(500).json({
        message: err.message,
      });
    }
  }
);




router.post(
  "/guardian/cancel-removal",
  async (req, res) => {
    try {
      const { guardianId, patientId } =
        req.body;

      await User.findByIdAndUpdate(
        guardianId,
        {
          $pull: {
            "guardianInfo.pendingRemoval":
              {
                patientId,
              },
          },
        }
      );

      res.json({
        message: "Removal cancelled",
      });
    } catch (err) {
      res.status(500).json({
        message: err.message,
      });
    }
  }
);

router.post(
  "/guardian/add-patient",
  async (req, res) => {
    try {
      const {
        guardianId,
        patientId,
      } = req.body;

      const patient =
        await User.findById(patientId);

      if (
        !patient ||
        patient.role !== "patient"
      ) {
        return res.status(404).json({
          message: "Patient not found",
        });
      }

      await User.findByIdAndUpdate(
        guardianId,
        {
          $addToSet: {
            "guardianInfo.dependents":
              patientId,
          },
        }
      );

      res.json({
        success: true,
      });
    } catch (e) {
      res.status(500).json({
        message: e.message,
      });
    }
  }
);




router.put(
  "/:id/change-password",
  async (req, res) => {
    try {
      const {
        currentPassword,
        newPassword,
      } = req.body;

      const user =
        await User.findById(
          req.params.id
        );

      const isMatch =
        await bcrypt.compare(
          currentPassword,
          user.password
        );

      if (!isMatch) {
        return res.status(400).json({
          message:
            "Current password incorrect",
        });
      }

      user.password =
        await bcrypt.hash(
          newPassword,
          10
        );

      await user.save();

      res.json({
        success: true,
      });
    } catch (err) {
      res.status(500).json({
        message: err.message,
      });
    }
  }
);

module.exports = router;