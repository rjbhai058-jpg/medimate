const mongoose = require("mongoose");

const medicationLogSchema =
  new mongoose.Schema(
    {
      medicationId: {
        type:
          mongoose.Schema.Types.ObjectId,
        ref: "Medication",
        required: true,
      },

      patientId: {
        type:
          mongoose.Schema.Types.ObjectId,
        ref: "User",
        required: true,
      },

      scheduledDate: {
        type: Date,
        required: true,
      },

      scheduledTime: {
        type: String,
        required: true,
      },

      status: {
        type: String,
        enum: [
          "pending",
          "taken",
          "missed",
        ],
        default: "pending",
      },

      takenAt: {
        type: Date,
      },

      notes: String,
    },
    {
      timestamps: true,
    }
  );

module.exports = mongoose.model(
  "MedicationLog",
  medicationLogSchema
);