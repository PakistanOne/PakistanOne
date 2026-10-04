const mongoose = require("mongoose");
const path = require("path");
const fs = require("fs");

require("dotenv").config({
  path: path.join(__dirname, "../../.env"),
});

const AsmaUlHusna = require("../models/AsmaUlHusna");

async function importAsmaUlHusna() {
  try {
    // -----------------------------------------
    // 1. Check MongoDB connection string
    // -----------------------------------------
    if (!process.env.MONGO_URI) {
      throw new Error("MONGO_URI is missing from .env");
    }

    // -----------------------------------------
    // 2. Read JSON file
    // -----------------------------------------
    const jsonPath = path.join(
      __dirname,
      "../data/asma-ul-husna/asma-ul-husna.json"
    );

    const rawData = fs.readFileSync(jsonPath, "utf8");
    const names = JSON.parse(rawData);

    // -----------------------------------------
    // 3. Validate basic structure
    // -----------------------------------------
    if (!Array.isArray(names)) {
      throw new Error(
        "asma-ul-husna.json must contain an array."
      );
    }

    if (names.length !== 99) {
      throw new Error(
        `Expected exactly 99 names, but found ${names.length}. Import cancelled.`
      );
    }

    // -----------------------------------------
    // 4. Validate every record
    // -----------------------------------------
    const requiredFields = [
      "number",
      "arabic",
      "transliteration",
      "meaningEnglish",
      "meaningUrdu",
    ];

    for (const name of names) {
      for (const field of requiredFields) {
        if (
          name[field] === undefined ||
          name[field] === null ||
          name[field] === ""
        ) {
          throw new Error(
            `Missing "${field}" in name number ${name.number || "unknown"}.`
          );
        }
      }
    }

    // -----------------------------------------
    // 5. Check numbers 1-99
    // -----------------------------------------
    const numbers = names.map((name) => name.number);

    const uniqueNumbers = new Set(numbers);

    if (uniqueNumbers.size !== 99) {
      throw new Error(
        "Duplicate name numbers found. Import cancelled."
      );
    }

    for (let number = 1; number <= 99; number++) {
      if (!uniqueNumbers.has(number)) {
        throw new Error(
          `Name number ${number} is missing. Import cancelled.`
        );
      }
    }

    console.log("✅ JSON validation passed");
    console.log("✅ Exactly 99 records found");
    console.log("✅ Numbers 1-99 are present and unique");

    // -----------------------------------------
    // 6. Connect to MongoDB
    // -----------------------------------------
    await mongoose.connect(process.env.MONGO_URI);

    console.log("✅ MongoDB connected");

    // -----------------------------------------
    // 7. Import without changing text
    // -----------------------------------------
    for (const name of names) {
      await AsmaUlHusna.updateOne(
        {
          number: name.number,
        },
        {
          $set: {
            arabic: name.arabic,
            transliteration: name.transliteration,
            meaningEnglish: name.meaningEnglish,
            meaningUrdu: name.meaningUrdu,
          },

          $setOnInsert: {
            number: name.number,
          },
        },
        {
          upsert: true,
          runValidators: true,
        }
      );
    }

    // -----------------------------------------
    // 8. Confirm database count
    // -----------------------------------------
    const databaseCount = await AsmaUlHusna.countDocuments();

    console.log("====================================");
    console.log("✅ Asma-ul-Husna imported successfully");
    console.log(`✅ Records processed: ${names.length}`);
    console.log(`✅ Records in collection: ${databaseCount}`);
    console.log("✅ Arabic and meanings were not modified");
    console.log("====================================");
  } catch (error) {
    console.error("❌ Asma-ul-Husna import failed:");
    console.error(error.message);

    process.exitCode = 1;
  } finally {
    if (mongoose.connection.readyState !== 0) {
      await mongoose.disconnect();
      console.log("🔌 MongoDB disconnected");
    }
  }
}

importAsmaUlHusna();