const express = require("express");
const bcrypt = require("bcryptjs");
const jwt = require("jsonwebtoken");

const User = require("./user.model");

const router = express.Router();

/*
==================
SIGNUP
==================
*/

router.post("/signup", async (req, res) => {
  try {
    const {
      role,
      firstName,
      lastName,
      email,
      password,

      // Patient
      dateOfBirth,
      gender,
      bloodType,
      conditions,

      // Doctor
      specialty,
      pmdcLicenseNumber,
      experienceYears,
      hospitalOrClinic,
      licenseDocument,

      // Guardian
      phoneNumber,
      relationshipToPatient,
      dependents,
    } = req.body;

    // Basic validation
    if (
      !role ||
      !firstName ||
      !lastName ||
      !email ||
      !password
    ) {
      return res.status(400).json({
        message: "Missing required fields",
      });
    }

    const existingUser = await User.findOne({ email });

    if (existingUser) {
      return res.status(400).json({
        message: "Email already exists",
      });
    }

    const hashedPassword = await bcrypt.hash(password, 10);

    let userData = {
      role,
      firstName,
      lastName,
      email,
      password: hashedPassword,
    };

    /*
    ==================
    PATIENT
    ==================
    */
    if (role === "patient") {
      if (!dateOfBirth || !gender || !bloodType) {
        return res.status(400).json({
          message:
            "Date of birth, gender and blood type are required",
        });
      }

      userData.patientInfo = {
        dateOfBirth,
        gender,
        bloodType,
        conditions: conditions || [],
      };
    }

    /*
    ==================
    DOCTOR
    ==================
    */
    else if (role === "doctor") {
      if (
        !specialty ||
        !pmdcLicenseNumber ||
        !experienceYears ||
        !hospitalOrClinic
      ) {
        return res.status(400).json({
          message:
            "All doctor fields are required",
        });
      }

      userData.doctorInfo = {
        specialty,
        pmdcLicenseNumber,
        experienceYears,
        hospitalOrClinic,
        licenseDocument,
        verificationStatus: "pending",
      };
    }

    /*
    ==================
    GUARDIAN
    ==================
    */
    else if (role === "guardian") {
      if (
        !phoneNumber ||
        !relationshipToPatient
      ) {
        return res.status(400).json({
          message:
            "Phone number and relationship are required",
        });
      }

      userData.guardianInfo = {
        phoneNumber,
        relationshipToPatient,
        dependents: dependents || [],
      };
    }
    else {
      return res.status(400).json({
        message: "Invalid role",
      });
    }

    const user = await User.create(userData);

    const token = jwt.sign(
      {
        id: user._id,
        role: user.role,
      },
      process.env.JWT_SECRET,
      {
        expiresIn: "7d",
      }
    );

    res.status(201).json({
      message: "Account created successfully",
      token,
      user,
    });
  } catch (error) {
    res.status(500).json({
      message: error.message,
    });
  }
});

/*
==================
LOGIN
==================
*/

router.post("/login", async (req, res) => {
  try {
    const { email, password } = req.body;

    const user = await User.findOne({ email });

    if (!user) {
      return res.status(400).json({
        message: "Invalid credentials",
      });
    }

    const isMatch = await bcrypt.compare(
      password,
      user.password
    );

    if (!isMatch) {
      return res.status(400).json({
        message: "Invalid credentials",
      });
    }

    const token = jwt.sign(
      { id: user._id },
      process.env.JWT_SECRET,
      { expiresIn: "7d" }
    );

    res.json({
      token,
      user,
    });
  } catch (error) {
    res.status(500).json({
      message: error.message,
    });
  }
});

router.get("/users" ,async (req,res)=>{
try {
    const users = await User.find();

    res.status(200).json({
      success: true,
      count: users.length,
      users,
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: error.message,
    });
  }

});

module.exports = router;