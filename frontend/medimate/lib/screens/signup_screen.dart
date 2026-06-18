import 'package:flutter/material.dart';
import 'dart:ui';
import '../services/auth_service.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  String selectedRole = "patient";

  Widget _bloodTypeItem(String type) {
    return InkWell(
      onTap: () {
        setState(() {
          bloodType = type;
          bloodTypeOpen = false;
        });
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Text(
          type,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }

  Widget _genderItem(String value, IconData icon, Color color) {
    return InkWell(
      onTap: () {
        setState(() {
          gender = value;
          genderOpen = false;
        });
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 12),
            Text(
              value,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  final AuthService _authService = AuthService();
  bool isLoading = false;
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final dobController = TextEditingController();

  final specialtyController = TextEditingController();
  final pmdcController = TextEditingController();
  final experienceController = TextEditingController();
  final hospitalController = TextEditingController();

  final phoneController = TextEditingController();

  bool obscurePassword = true;

  String? gender;
  bool genderOpen = false;
  String? bloodType;
  bool bloodTypeOpen = false;
  String? relationship;

  List<String> selectedConditions = [];

  final List<String> conditions = [
    "Diabetes",
    "Hypertension",
    "Asthma",
    "Heart Disease",
    "Thyroid",
  ];

  Color get roleColor {
    switch (selectedRole) {
      case "doctor":
        return const Color(0xff7C5CFC);

      case "guardian":
        return const Color(0xff1BA784);

      default:
        return const Color(0xff0E8CB8);
    }
  }

  void showLoadingDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.2),
      builder: (_) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
        child: Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Padding(
            padding: EdgeInsets.all(25),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 20),
                Text(
                  "Creating Account...",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void hideLoadingDialog() {
    Navigator.of(context, rootNavigator: true).pop();
  }

  Future<void> showSuccessDialog() async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TweenAnimationBuilder<double>(
                duration: const Duration(milliseconds: 900),
                curve: Curves.elasticOut,
                tween: Tween(begin: 0.0, end: 1.0),
                builder: (context, value, child) {
                  return Opacity(
                    opacity: value.clamp(0.0, 1.0),
                    child: Transform.scale(
                      scale: value,
                      child: Container(
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(
                          color: Colors.green,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.green.withOpacity(0.3),
                              blurRadius: 20,
                              spreadRadius: 5,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          size: 55,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 20),
              const Text(
                "Account Created Successfully",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> selectDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
      initialDate: DateTime(2000),
    );

    if (picked != null) {
      dobController.text = "${picked.day}/${picked.month}/${picked.year}";
    }
  }

  Widget roleButton(String role, String title, Color color) {
    bool isSelected = selectedRole == role;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedRole = role;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? color : Colors.white,
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: color),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: isSelected ? Colors.white : color,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget buildTextField({
    required String hint,
    required TextEditingController controller,
    bool readOnly = false,
    VoidCallback? onTap,
    IconData? icon,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextField(
        controller: controller,
        readOnly: readOnly,
        onTap: onTap,
        decoration: InputDecoration(
          prefixIcon: icon != null ? Icon(icon) : null,
          hintText: hint,
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 18,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget buildPatientForm() {
    return Column(
      children: [
        buildTextField(hint: "First Name", controller: firstNameController),
        buildTextField(hint: "Last Name", controller: lastNameController),
        buildTextField(
          hint: "Date of Birth",
          controller: dobController,
          readOnly: true,
          onTap: selectDate,
          icon: Icons.calendar_month,
        ),

        AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          margin: const EdgeInsets.only(bottom: 15),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () {
                  setState(() {
                    genderOpen = !genderOpen;
                  });
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 18,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          gender ?? "Gender",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: gender == "Male"
                                ? const Color(0xFF2196F3)
                                : gender == "Female"
                                ? const Color.fromARGB(255, 255, 0, 212)
                                : gender == "Other"
                                ? const Color(0xFF9C27B0)
                                : Colors.grey.shade600,
                          ),
                        ),
                      ),
                      AnimatedRotation(
                        turns: genderOpen ? 0.5 : 0,
                        duration: const Duration(milliseconds: 250),
                        child: const Icon(Icons.keyboard_arrow_down),
                      ),
                    ],
                  ),
                ),
              ),

              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: AnimatedSize(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.fastOutSlowIn,
                  child: genderOpen
                      ? Column(
                          children: [
                            _genderItem(
                              "Male",
                              Icons.male,
                              const Color(0xFF2196F3),
                            ),
                            _genderItem(
                              "Female",
                              Icons.female,
                              const Color.fromARGB(255, 255, 0, 204),
                            ),
                            _genderItem(
                              "Other",
                              Icons.transgender,
                              const Color(0xFF9C27B0),
                            ),
                          ],
                        )
                      : const SizedBox.shrink(),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 15),

        AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.fastOutSlowIn,
          margin: const EdgeInsets.only(bottom: 15),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () {
                  setState(() {
                    bloodTypeOpen = !bloodTypeOpen;
                  });
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 18,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          bloodType ?? "Blood Type",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: bloodType == null
                                ? Colors.grey.shade600
                                : const Color(0xFFE53935),
                          ),
                        ),
                      ),

                      const Icon(
                        Icons.bloodtype,
                        color: Color(0xFFE53935),
                        size: 22,
                      ),

                      const SizedBox(width: 8),

                      AnimatedRotation(
                        turns: bloodTypeOpen ? 0.5 : 0,
                        duration: const Duration(milliseconds: 250),
                        child: const Icon(Icons.keyboard_arrow_down),
                      ),
                    ],
                  ),
                ),
              ),

              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: AnimatedSize(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.fastOutSlowIn,
                  child: bloodTypeOpen
                      ? Column(
                          children: [
                            _bloodTypeItem("A+"),
                            _bloodTypeItem("A-"),
                            _bloodTypeItem("B+"),
                            _bloodTypeItem("B-"),
                            _bloodTypeItem("AB+"),
                            _bloodTypeItem("AB-"),
                            _bloodTypeItem("O+"),
                            _bloodTypeItem("O-"),
                          ],
                        )
                      : const SizedBox.shrink(),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            "Conditions",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade700,
            ),
          ),
        ),

        const SizedBox(height: 10),

        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ...conditions.map((condition) {
              bool selected = selectedConditions.contains(condition);

              return GestureDetector(
                onTap: () {
                  setState(() {
                    if (selected) {
                      selectedConditions.remove(condition);
                    } else {
                      selectedConditions.add(condition);
                    }
                  });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: selected ? Colors.blue : Colors.grey.shade300,
                      width: selected ? 2 : 1,
                    ),
                  ),
                  child: Text(
                    condition,
                    style: TextStyle(
                      color: selected ? Colors.blue : Colors.black87,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ),
              );
            }),

            // Add Custom Condition Button
            GestureDetector(
              onTap: () async {
                final controller = TextEditingController();

                final result = await showDialog<String>(
                  context: context,
                  builder: (context) {
                    return AlertDialog(
                      title: const Text("Add Condition"),
                      content: TextField(
                        controller: controller,
                        autofocus: true,
                        decoration: const InputDecoration(
                          hintText: "Enter condition",
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text("Cancel"),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context, controller.text.trim());
                          },
                          child: const Text("Add"),
                        ),
                      ],
                    );
                  },
                );

                if (result != null && result.isNotEmpty) {
                  setState(() {
                    if (!conditions.contains(result)) {
                      conditions.add(result);
                    }

                    if (!selectedConditions.contains(result)) {
                      selectedConditions.add(result);
                    }
                  });
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.blue, width: 1.5),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add, size: 18, color: Colors.blue),
                    SizedBox(width: 4),
                    Text(
                      "Add",
                      style: TextStyle(
                        color: Colors.blue,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        buildTextField(
          hint: "Email",
          controller: emailController,
          icon: Icons.email_outlined,
        ),

        TextField(
          controller: passwordController,
          obscureText: obscurePassword,
          decoration: inputDecoration(hint: "Password").copyWith(
            suffixIcon: IconButton(
              icon: Icon(
                obscurePassword ? Icons.visibility_off : Icons.visibility,
              ),
              onPressed: () {
                setState(() {
                  obscurePassword = !obscurePassword;
                });
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget buildDoctorForm() {
    return Column(
      children: [
        buildTextField(hint: "First Name", controller: firstNameController),
        buildTextField(hint: "Last Name", controller: lastNameController),
        buildTextField(hint: "Email", controller: emailController),

        buildTextField(hint: "Specialty", controller: specialtyController),

        buildTextField(hint: "PMDC License Number", controller: pmdcController),

        buildTextField(
          hint: "Years of Experience",
          controller: experienceController,
        ),

        buildTextField(
          hint: "Hospital / Clinic",
          controller: hospitalController,
        ),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            color: Colors.white,
          ),
          child: const Row(
            children: [
              Icon(Icons.upload_file),
              SizedBox(width: 10),
              Text("Upload License"),
            ],
          ),
        ),

        const SizedBox(height: 15),

        TextField(
          controller: passwordController,
          obscureText: obscurePassword,
          decoration: inputDecoration(hint: "Password"),
        ),
      ],
    );
  }

  Widget buildGuardianForm() {
    return Column(
      children: [
        buildTextField(hint: "First Name", controller: firstNameController),
        buildTextField(hint: "Last Name", controller: lastNameController),

        buildTextField(hint: "Phone Number", controller: phoneController),

        DropdownButtonFormField<String>(
          value: relationship,
          decoration: inputDecoration(),
          hint: const Text("Relationship"),
          items: [
            "Parent",
            "Spouse",
            "Sibling",
            "Child",
            "Caregiver",
            "Other",
          ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
          onChanged: (value) {
            setState(() {
              relationship = value;
            });
          },
        ),

        const SizedBox(height: 15),

        buildTextField(hint: "Email", controller: emailController),

        TextField(
          controller: passwordController,
          obscureText: obscurePassword,
          decoration: inputDecoration(hint: "Password"),
        ),
      ],
    );
  }

  InputDecoration inputDecoration({String? hint}) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    );
  }

  Widget currentForm() {
    switch (selectedRole) {
      case "doctor":
        return buildDoctorForm();

      case "guardian":
        return buildGuardianForm();

      default:
        return buildPatientForm();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF4F8FC),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    roleButton("patient", "Patient", const Color(0xff0E8CB8)),
                    const SizedBox(width: 8),
                    roleButton("doctor", "Doctor", const Color(0xff7C5CFC)),
                    const SizedBox(width: 8),
                    roleButton("guardian", "Guardian", const Color(0xff1BA784)),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xffEAF6FB),
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 15),

                    Text(
                      selectedRole == "patient"
                          ? "Patient Information"
                          : selectedRole == "doctor"
                          ? "Doctor Information"
                          : "Guardian Information",
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 25),

                    currentForm(),

                    const SizedBox(height: 30),

                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: roleColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: () async {
                          try {
                            showLoadingDialog();
                            Map<String, dynamic> response;

                            if (selectedRole == "patient") {
                              response = await _authService.signupPatient(
                                firstName: firstNameController.text.trim(),
                                lastName: lastNameController.text.trim(),
                                email: emailController.text.trim(),
                                password: passwordController.text.trim(),
                                dateOfBirth: dobController.text.trim(),
                                gender: gender ?? "",
                                bloodType: bloodType ?? "",
                                conditions: selectedConditions,
                              );
                            } else if (selectedRole == "doctor") {
                              response = await _authService.signupDoctor(
                                firstName: firstNameController.text.trim(),
                                lastName: lastNameController.text.trim(),
                                email: emailController.text.trim(),
                                password: passwordController.text.trim(),
                                specialty: specialtyController.text.trim(),
                                pmdcLicenseNumber: pmdcController.text.trim(),
                                experienceYears:
                                    int.tryParse(
                                      experienceController.text.trim(),
                                    ) ??
                                    0,
                                hospitalOrClinic: hospitalController.text
                                    .trim(),
                              );
                            } else {
                              response = await _authService.signupGuardian(
                                firstName: firstNameController.text.trim(),
                                lastName: lastNameController.text.trim(),
                                email: emailController.text.trim(),
                                password: passwordController.text.trim(),
                                phoneNumber: phoneController.text.trim(),
                                relationshipToPatient: relationship ?? "",
                              );
                            }

                            if (!mounted) return;
                            hideLoadingDialog();

                            await showSuccessDialog();

                            print(response);
                          } catch (e) {
                            if (!mounted) return;

                            hideLoadingDialog();

                            await showSuccessDialog();
                          }
                        },
                        child: const Text(
                          "Create Account",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
