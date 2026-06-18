const mongoose = require("mongoose");

const medicationSchema = new mongoose.Schema({
  patientId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: "User",
    required: true,
  },

  createdBy: {
    type: mongoose.Schema.Types.ObjectId,
    ref: "User",
    required: true,
  },

  createdByRole: {
    type: String,
    enum: ["patient", "caregiver", "doctor"],
    required: true,
  },
  medicineName: {
    type: String,
    required: true,
  },
  durationDays: {
  type: Number,
  default: 14,
},

  dosage: {
    type: String,
    required: true,
  },

  instructions: {
    type: String,
    default: "",
  },

  medicationType: {
    type: String,
    default: "tablet",
  },

  scheduleTimes: [{
    type: String,
  }],

  startDate: {
    type: Date,
    required: true,
  },

  endDate: {
    type: Date,
    default: null,
  },

  isActive: {
    type: Boolean,
    default: true,
  },

  frequency: {
  type: String,
  default: "Once Daily",
},
pushReminders: {
  type: Boolean,
  default: true,
},

guardianAlerts: {
  type: Boolean,
  default: true,
},

refillReminder: {
  type: Boolean,
  default: false,
},

}, {
  timestamps: true,
});
module.exports = mongoose.model(
  "Medication",
  medicationSchema
);