class MedicationLogModel {
  final String logId;
  final String medicationId;

  final String medicineName;
  final String dosage;
  final String medicationType;

  String status;

  final String scheduledTime;

  final DateTime scheduledDate;

  MedicationLogModel({
    required this.logId,
    required this.medicationId,
    required this.medicineName,
    required this.dosage,
    required this.medicationType,
    required this.status,
    required this.scheduledTime,
    required this.scheduledDate,
  });

  factory MedicationLogModel.fromJson(Map<String, dynamic> json) {
    final medication = json["medicationId"] ?? {};

    return MedicationLogModel(
      logId: json["_id"] ?? "",
      medicationId: medication["_id"] ?? "",
      medicineName: medication["medicineName"] ?? "",
      dosage: medication["dosage"] ?? "",
      medicationType: medication["medicationType"] ?? "",
      status: json["status"] ?? "pending",
      scheduledTime: json["scheduledTime"] ?? "",
      scheduledDate: DateTime.parse(json["scheduledDate"]),
    );
  }
}
