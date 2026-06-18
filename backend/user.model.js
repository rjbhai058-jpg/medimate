const mongoose = require("mongoose");

const userSchema = new mongoose.Schema(
  {
    role: {
      type: String,
      enum: ["patient", "doctor", "guardian"],
      required: true,
    },

    // Common Fields
    firstName: {
      type: String,
      required: true,
      trim: true,
    },

    lastName: {
      type: String,
      required: true,
      trim: true,
    },

    email: {
      type: String,
      required: true,
      unique: true,
      lowercase: true,
    },

    password: {
      type: String,
      required: true,
    },

    profilePicture: {
      type: String,
      default: "",
    },

    // =====================
    // PATIENT FIELDS
    // =====================
    patientInfo: {
      dateOfBirth: Date,

      gender: {
        type: String,
        enum: ["Male", "Female", "Other"],
      },

      bloodType: {
        type: String,
        enum: [
          "A+",
          "A-",
          "B+",
          "B-",
          "AB+",
          "AB-",
          "O+",
          "O-",
        ],
      },

      conditions: [
        {
          type: String,
        },
      ],
    },

    // =====================
    // DOCTOR FIELDS
    // =====================
    doctorInfo: {
      specialty: String,

      pmdcLicenseNumber: String,

      experienceYears: Number,

      hospitalOrClinic: String,

      licenseDocument: String,

      verificationStatus: {
        type: String,
        enum: ["pending", "approved", "rejected"],
        default: "pending",
      },
    },

    // =====================
    // GUARDIAN FIELDS
    // =====================
    guardianInfo: {
      phoneNumber: String,

      relationshipToPatient: {
        type: String,
        enum: [
          "Parent",
          "Spouse",
          "Sibling",
          "Child",
          "Caregiver",
          "Other",
        ],
      },

      dependents: [
  {
    type: mongoose.Schema.Types.ObjectId,
    ref: "User",
  },
],

pendingRemoval: [
  {
    patientId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: "User",
    },

    removeAt: {
      type: Date,
    },
  },
],
    },

    isActive: {
      type: Boolean,
      default: true,
    },
  },
  {
    timestamps: true,
  }
);

module.exports = mongoose.model("User", userSchema);