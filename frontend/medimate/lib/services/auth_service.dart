import 'dart:convert';
import '../services/auth_service.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  // Android Emulator
  static const String baseUrl = "http://10.0.2.2:5000/api/auth";

  // Physical Device
  // static const String baseUrl = "http://192.168.1.100:5000/api/auth";

  Future<Map<String, dynamic>> signupPatient({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String dateOfBirth,
    required String gender,
    required String bloodType,
    required List<String> conditions,
  }) async {
    final response = await http.post(
      Uri.parse("$baseUrl/signup"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "role": "patient",
        "firstName": firstName,
        "lastName": lastName,
        "email": email,
        "password": password,
        "dateOfBirth": dateOfBirth,
        "gender": gender,
        "bloodType": bloodType,
        "conditions": conditions,
      }),
    );

    return jsonDecode(response.body);
  }

  Future<Map<String, dynamic>> signupDoctor({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String specialty,
    required String pmdcLicenseNumber,
    required int experienceYears,
    required String hospitalOrClinic,
    String licenseDocument = "",
  }) async {
    final response = await http.post(
      Uri.parse("$baseUrl/signup"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "role": "doctor",
        "firstName": firstName,
        "lastName": lastName,
        "email": email,
        "password": password,
        "specialty": specialty,
        "pmdcLicenseNumber": pmdcLicenseNumber,
        "experienceYears": experienceYears,
        "hospitalOrClinic": hospitalOrClinic,
        "licenseDocument": licenseDocument,
      }),
    );

    return jsonDecode(response.body);
  }

  Future<Map<String, dynamic>> signupGuardian({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String phoneNumber,
    required String relationshipToPatient,
  }) async {
    final response = await http.post(
      Uri.parse("$baseUrl/signup"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "role": "guardian",
        "firstName": firstName,
        "lastName": lastName,
        "email": email,
        "password": password,
        "phoneNumber": phoneNumber,
        "relationshipToPatient": relationshipToPatient,
        "dependents": [],
      }),
    );

    return jsonDecode(response.body);
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    print("================================");
    print("EMAIL: $email");
    print("PASSWORD: $password");
    print("URL: $baseUrl/login");

    final response = await http.post(
      Uri.parse("$baseUrl/login"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"email": email, "password": password}),
    );

    print("STATUS CODE: ${response.statusCode}");
    print("RESPONSE BODY: ${response.body}");
    print("================================");

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      final prefs = await SharedPreferences.getInstance();

      await prefs.setString("token", data["token"]);
      await prefs.setString("user", jsonEncode(data["user"]));
    }

    return data;
  }

  Future<Map<String, dynamic>?> getLoggedInUser() async {
    final prefs = await SharedPreferences.getInstance();

    final userString = prefs.getString("user");

    if (userString == null) return null;

    return jsonDecode(userString);
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getString("token") != null;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.clear();
  }
}
