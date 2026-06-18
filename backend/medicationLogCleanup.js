const cron = require("node-cron");

const MedicationLog =
  require("./medicationLog.model");

cron.schedule(
  "*/15 * * * *",
  async () => {
    const now = new Date();

    const pendingLogs =
      await MedicationLog.find({
        status: "pending",
      });

    for (const log of pendingLogs) {
      const scheduled =
        new Date(log.scheduledDate);

      const parts =
        log.scheduledTime.split(":");

      scheduled.setHours(
        parseInt(parts[0]),
      );

      scheduled.setMinutes(
        parseInt(parts[1]),
      );

      if (scheduled < now) {
        log.status = "missed";

        await log.save();
      }
    }
  }
);