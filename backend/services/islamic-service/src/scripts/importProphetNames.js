const mongoose = require("mongoose");

const path = require("path");

const fs = require("fs");

require("dotenv").config({
  path: path.join(__dirname, "../../.env"),
});

const ProphetName = require("../models/ProphetName");

class ImportProphetNamesRunner {
  constructor({
    mongoose: providedMongoose = mongoose,
    path: providedPath = path,
    fs: providedFs = fs,
    ProphetName: providedProphetName = ProphetName,
  } = {}) {
    this.mongoose = providedMongoose;
    this.path = providedPath;
    this.fs = providedFs;
    this.ProphetName = providedProphetName;
  }

  async importProphetNames() {
    try {
      // ==========================================
      // 1. Check MongoDB connection string
      // ==========================================
      if (!process.env.MONGO_URI) {
        throw new Error("MONGO_URI is missing from .env");
      }

      // ==========================================
      // 2. Read prophet-names.json
      // ==========================================
      const jsonPath = this.path.join(
        __dirname,
        "../data/prophet-names/prophet-names.json"
      );

      const rawData = this.fs.readFileSync(jsonPath, "utf8");
      const names = JSON.parse(rawData);

      // ==========================================
      // 3. Basic validation
      // ==========================================
      if (!Array.isArray(names)) {
        throw new Error(
          "prophet-names.json must contain an array."
        );
      }

      if (names.length !== 99) {
        throw new Error(
          `Expected exactly 99 names, but found ${names.length}. Import cancelled.`
        );
      }

      // ==========================================
      // 4. Validate required fields
      // ==========================================
      const requiredFields = [
        "order",
        "arabic",
        "name",
        "meaning",
        "meaningUrdu",
        "reference",
      ];

      for (const item of names) {
        for (const field of requiredFields) {
          if (
            item[field] === undefined ||
            item[field] === null ||
            item[field] === ""
          ) {
            throw new Error(
              `Missing "${field}" in record ${
                item.order || "unknown"
              }. Import cancelled.`
            );
          }
        }
      }

      // ==========================================
      // 5. Validate order numbers 1-99
      // ==========================================
      const orders = names.map((item) => item.order);
      const uniqueOrders = new Set(orders);

      if (uniqueOrders.size !== 99) {
        throw new Error(
          "Duplicate order numbers found. Import cancelled."
        );
      }

      for (let order = 1; order <= 99; order++) {
        if (!uniqueOrders.has(order)) {
          throw new Error(
            `Order number ${order} is missing. Import cancelled.`
          );
        }
      }

      console.log("✅ Prophet Names JSON validation passed");
      console.log("✅ Exactly 99 records found");
      console.log("✅ Order numbers 1-99 are present and unique");

      // ==========================================
      // 6. Connect to MongoDB
      // ==========================================
      await this.mongoose.connect(process.env.MONGO_URI);

      console.log("✅ MongoDB connected");

      // ==========================================
      // 7. Import records
      // ==========================================
      // updateOne + upsert makes the script
      // safe to run again without intentionally
      // creating another record for the same order.
      for (const item of names) {
        await this.ProphetName.updateOne(
          {
            order: item.order,
          },
          {
            $set: {
              arabic: item.arabic,
              name: item.name,
              meaning: item.meaning,
              meaningUrdu: item.meaningUrdu,
              reference: item.reference,
            },

            $setOnInsert: {
              order: item.order,
            },
          },
          {
            upsert: true,
            runValidators: true,
          }
        );
      }

      // ==========================================
      // 8. Confirm MongoDB count
      // ==========================================
      const databaseCount =
        await this.ProphetName.countDocuments();

      console.log("====================================");
      console.log("✅ Prophet Names imported successfully");
      console.log(`✅ Records processed: ${names.length}`);
      console.log(
        `✅ Records in collection: ${databaseCount}`
      );
      console.log(
        "✅ Source text was stored without modification"
      );
      console.log("====================================");
    } catch (error) {
      console.error("❌ Prophet Names import failed:");
      console.error(error.message);

      process.exitCode = 1;
    } finally {
      if (this.mongoose.connection.readyState !== 0) {
        await this.mongoose.disconnect();
        console.log("🔌 MongoDB disconnected");
      }
    }
  }

  run() {
    return this.importProphetNames();
  }
}

const instance = new ImportProphetNamesRunner();
if (require.main === module) {
  void instance.run();
}
module.exports = { ImportProphetNamesRunner, instance };
