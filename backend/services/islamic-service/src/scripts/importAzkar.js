require("dotenv").config();

const mongoose = require("mongoose");

const Azkar = require("../models/Azkar");

const azkarData = require("../data/azkar.json");

class ImportAzkarRunner {
  constructor({
    mongoose: providedMongoose = mongoose,
    Azkar: providedAzkar = Azkar,
    azkarData: providedAzkarData = azkarData,
  } = {}) {
    this.mongoose = providedMongoose;
    this.Azkar = providedAzkar;
    this.azkarData = providedAzkarData;
  }

  validateData() {
    if (!Array.isArray(this.azkarData) || this.azkarData.length === 0) {
      throw new Error("Azkar JSON must contain at least one record.");
    }

    const uniqueKeys = new Set();

    for (const item of this.azkarData) {
      if (!item.category || typeof item.category !== "string") {
        throw new Error("Every Azkar record must have a category.");
      }

      if (!Number.isInteger(item.order) || item.order < 1) {
        throw new Error(
          `Invalid order in category: ${item.category}`
        );
      }

      if (!item.title || typeof item.title !== "string") {
        throw new Error(
          `Missing title in ${item.category} #${item.order}`
        );
      }

      if (!item.arabic || typeof item.arabic !== "string") {
        throw new Error(
          `Missing Arabic text in ${item.category} #${item.order}`
        );
      }

      if (
        !Number.isInteger(item.repeatCount) ||
        item.repeatCount < 1
      ) {
        throw new Error(
          `Invalid repeatCount in ${item.category} #${item.order}`
        );
      }

      const key = `${item.category}:${item.order}`;

      if (uniqueKeys.has(key)) {
        throw new Error(
          `Duplicate category/order combination: ${key}`
        );
      }

      uniqueKeys.add(key);
    }

    console.log("✅ Azkar JSON validation passed");
    console.log(`✅ ${this.azkarData.length} Azkar records found`);
  }

  async importAzkar() {
    try {
      this.validateData();

      if (!process.env.MONGO_URI) {
        throw new Error("MONGO_URI is missing from .env");
      }

      await this.mongoose.connect(process.env.MONGO_URI);

      console.log("✅ MongoDB connected");

      for (const item of this.azkarData) {
        await this.Azkar.findOneAndUpdate(
          {
            category: item.category,
            order: item.order,
          },
          {
            $set: item,
          },
          {
            upsert: true,
            new: true,
            runValidators: true,
          }
        );
      }

      const count = await this.Azkar.countDocuments();

      console.log("====================================");
      console.log("✅ Azkar imported successfully");
      console.log(`✅ Records processed: ${this.azkarData.length}`);
      console.log(`✅ Records in collection: ${count}`);
      console.log("====================================");
    } catch (error) {
      console.error("❌ Azkar import failed");
      console.error(error.message);
      process.exitCode = 1;
    } finally {
      await this.mongoose.disconnect();
      console.log("🔌 MongoDB disconnected");
    }
  }

  run() {
    return this.importAzkar();
  }
}

const instance = new ImportAzkarRunner();
if (require.main === module) {
  void instance.run();
}
module.exports = { ImportAzkarRunner, instance };
