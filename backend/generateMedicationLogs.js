const MedicationLog =
  require("./medicationLog.model");

module.exports =
async function generateMedicationLogs(
  medication
) {
  const logs = [];

  const startDate =
    new Date(medication.startDate);

  for (
    let day = 0;
    day < medication.durationDays;
    day++
  ) {
    const currentDate =
      new Date(startDate);

    currentDate.setDate(
      currentDate.getDate() + day
    );

    for (const time of medication.scheduleTimes) {
      logs.push({
        medicationId:
          medication._id,

        patientId:
          medication.patientId,

        scheduledDate:
          currentDate,

        scheduledTime:
          time,

        status: "pending",
      });
    }
  }

  await MedicationLog.insertMany(
    logs
  );
};