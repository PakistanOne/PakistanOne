const mongoose = require("mongoose");

const path = require("path");

const fs = require("fs");

require("dotenv").config({
  path: path.join(__dirname, "../../.env"),
});

const PrayerTiming = require("../models/PrayerTiming");

class ImportPrayerCalendarRunner {
  constructor({
    mongoose: providedMongoose = mongoose,
    path: providedPath = path,
    fs: providedFs = fs,
    PrayerTiming: providedPrayerTiming = PrayerTiming,
  } = {}) {
    this.mongoose = providedMongoose;
    this.path = providedPath;
    this.fs = providedFs;
    this.PrayerTiming = providedPrayerTiming;
  }

  async importPrayerCalendar() {
    try {
      // 1. Check MongoDB URI
      if (!process.env.MONGO_URI) {
        throw new Error("MONGO_URI is missing from .env");
      }

      // 2. Connect to MongoDB
      await this.mongoose.connect(process.env.MONGO_URI);

      console.log("✅ MongoDB connected");

      // 3. Locate prayer-calendar.json
      const calendarPath = this.path.join(
        __dirname,
        "../data/prayer-calendar/prayer-calendar.json"
      );

      // 4. Read the JSON exactly as stored
      const rawData = this.fs.readFileSync(calendarPath, "utf8");
      const prayerCalendar = JSON.parse(rawData);

      if (!Array.isArray(prayerCalendar)) {
        throw new Error("prayer-calendar.json must contain an array.");
      }

      console.log(
        `📖 Found ${prayerCalendar.length} prayer-calendar records`
      );

      // 5. Import each record WITHOUT changing any timing
      for (const record of prayerCalendar) {
        await this.PrayerTiming.updateOne(
          {
            month: record.month,
            day: record.day,
          },
          {
            $set: {
              subhSadiq: record.subhSadiq,
              sunrise: record.sunrise,
              zawal: record.zawal,
              mislAwwal: record.mislAwwal,
              asr: record.asr,
              maghrib: record.maghrib,
              isha: record.isha,
            },
            $setOnInsert: {
              month: record.month,
              day: record.day,
            },
          },
          {
            upsert: true,
          }
        );
      }

      console.log("====================================");
      console.log("✅ Prayer calendar imported successfully");
      console.log(`✅ Total records processed: ${prayerCalendar.length}`);
      console.log("✅ Prayer timings were NOT calculated or modified");
      console.log("====================================");
    } catch (error) {
      console.error("❌ Prayer calendar import failed:");
      console.error(error);
      process.exitCode = 1;
    } finally {
      await this.mongoose.disconnect();
      console.log("🔌 MongoDB disconnected");
    }
  }

  run() {
    return this.importPrayerCalendar();
  }
}

const instance = new ImportPrayerCalendarRunner();
if (require.main === module) {
  void instance.run();
}
module.exports = { ImportPrayerCalendarRunner, instance };
