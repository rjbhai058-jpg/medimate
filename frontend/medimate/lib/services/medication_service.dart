import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../models/medication_model.dart';
import '../services/notification_service.dart';

class MedicationService {
  static const String baseUrl = "http://10.0.2.2:5000/api/medications";

  Future<List<MedicationApiModel>> getPatientMedications(
    String patientId,
  ) async {
    final response = await http.get(Uri.parse("$baseUrl/patient/$patientId"));

    if (response.statusCode != 200) {
      return [];
    }

    final List data = jsonDecode(response.body);

    return data.map((item) => MedicationApiModel.fromJson(item)).toList();
  }

  static Future<List<MedicationApiModel>> getPatientMedicationsStatic(
    String patientId,
  ) async {
    final response = await http.get(Uri.parse("$baseUrl/patient/$patientId"));

    if (response.statusCode != 200) {
      return [];
    }

    final List data = jsonDecode(response.body);

    return data.map((item) => MedicationApiModel.fromJson(item)).toList();
  }

  Future<MedicationApiModel?> addMedication({
    required String patientId,
    required String medicineName,
    required String dosage,
    required String instructions,
    required String medicationType,
    required List<String> scheduleTimes,
    required String frequency,
    required bool pushReminders,
    required bool guardianAlerts,
    required bool refillReminder,
    required int durationDays,
  }) async {
    final startDate = DateTime.now();

    final response = await http.post(
      Uri.parse("$baseUrl/add"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "patientId": patientId,
        "createdBy": patientId,
        "createdByRole": "patient",
        "medicineName": medicineName,
        "dosage": dosage,
        "instructions": instructions,
        "medicationType": medicationType,
        "scheduleTimes": scheduleTimes,
        "frequency": frequency,
        "pushReminders": pushReminders,
        "guardianAlerts": guardianAlerts,
        "refillReminder": refillReminder,
        "durationDays": durationDays,
        "startDate": startDate.toIso8601String(),
      }),
    );
    print('ADD MEDICATION - STATUS: ${response.statusCode}');
    print('ADD MEDICATION - BODY: ${response.body}');

    if (response.statusCode == 201) {
      if (pushReminders) {
        await NotificationService.scheduleMedicationNotifications(
          medicineName: medicineName,
          dosage: dosage,
          scheduleTimes: scheduleTimes,
          startDate: startDate,
          durationDays: durationDays,
        );
      }

      if (response.body.isNotEmpty) {
        try {
          final data = jsonDecode(response.body);
          return MedicationApiModel.fromJson(data);
        } catch (_) {
          // fall through to returning a minimal created model
        }
      }

      return MedicationApiModel(
        id: "",
        medicineName: medicineName,
        dosage: dosage,
        instructions: instructions,
        medicationType: medicationType,
        scheduleTimes: scheduleTimes,
        status: "Upcoming",
        startDate: startDate,
        durationDays: durationDays,
      );
    }

    return null;
  }

  Future<bool> markMedicationTaken(String logId) async {
    final response = await http.post(Uri.parse("$baseUrl/log/$logId/take"));

    return response.statusCode == 200;
  }

  Future<List<MedicationApiModel>> getMedicationLogs(String patientId) async {
    final response = await http.get(Uri.parse("$baseUrl/report/$patientId"));

    if (response.statusCode != 200) {
      return [];
    }

    final List data = jsonDecode(response.body);

    return data.map((e) => MedicationApiModel.fromJson(e)).toList();
  }

  Future<List<MedicationApiModel>> getTodayMedications(String patientId) async {
    final response = await http.get(Uri.parse("$baseUrl/patient/$patientId"));

    if (response.statusCode != 200) {
      return [];
    }

    final List data = jsonDecode(response.body);

    return data.map((e) => MedicationApiModel.fromJson(e)).toList();
  }
}
