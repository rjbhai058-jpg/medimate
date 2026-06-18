class MedicationApiModel {
  final String id;
  final String medicineName;
  final String dosage;
  final String instructions;
  final String medicationType;
  String status;
  final List<String> scheduleTimes;

  final DateTime? startDate;
  final int durationDays;

  MedicationApiModel({
    required this.id,
    required this.medicineName,
    required this.dosage,
    required this.instructions,
    required this.medicationType,
    required this.scheduleTimes,
    required this.status,
    required this.startDate,
    required this.durationDays,
  });

  factory MedicationApiModel.fromJson(Map<String, dynamic> json) {
    final medicationJson = json["medication"] is Map<String, dynamic>
        ? json["medication"] as Map<String, dynamic>
        : json["medicationId"] is Map<String, dynamic>
        ? json["medicationId"] as Map<String, dynamic>
        : json;

    final rawScheduleTimes =
        medicationJson["scheduleTimes"] ??
        json["scheduleTimes"] ??
        json["scheduledTime"] ??
        [];
    final scheduleTimes = <String>[];

    if (rawScheduleTimes is List) {
      for (final item in rawScheduleTimes) {
        scheduleTimes.add(item?.toString() ?? "");
      }
    } else if (rawScheduleTimes is String && rawScheduleTimes.isNotEmpty) {
      scheduleTimes.add(rawScheduleTimes);
    }

    final status = json["status"] ?? medicationJson["status"] ?? "Upcoming";

    final startDateValue = medicationJson["startDate"] ?? json["startDate"];
    DateTime? startDate;
    if (startDateValue != null && startDateValue is String) {
      try {
        startDate = DateTime.parse(startDateValue);
      } catch (_) {
        startDate = null;
      }
    }

    return MedicationApiModel(
      id: json["_id"] ?? medicationJson["_id"] ?? "",
      medicineName: medicationJson["medicineName"] ?? "",
      dosage: medicationJson["dosage"] ?? "",
      instructions: medicationJson["instructions"] ?? "",
      medicationType: medicationJson["medicationType"] ?? "",
      scheduleTimes: scheduleTimes,
      status: status,
      startDate: startDate,
      durationDays:
          medicationJson["durationDays"] ?? json["durationDays"] ?? 14,
    );
  }
}
