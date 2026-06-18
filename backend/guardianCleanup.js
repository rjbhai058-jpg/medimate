const cron = require("node-cron");
const User = require("./user.model");

cron.schedule("0 * * * *", async () => {
  const now = new Date();

  const guardians = await User.find({
    role: "guardian",
  });

  for (const guardian of guardians) {
    const expired =
      guardian.guardianInfo.pendingRemoval.filter(
        (p) => p.removeAt <= now
      );

    if (!expired.length) continue;

    for (const item of expired) {
      guardian.guardianInfo.dependents =
        guardian.guardianInfo.dependents.filter(
          (id) =>
            id.toString() !==
            item.patientId.toString()
        );
    }

    guardian.guardianInfo.pendingRemoval =
      guardian.guardianInfo.pendingRemoval.filter(
        (p) => p.removeAt > now
      );

    await guardian.save();
  }
});