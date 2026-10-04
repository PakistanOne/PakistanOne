require("dotenv").config();

const mongoose = require("mongoose");
const Azkar = require("../models/Azkar");
const azkarData = require("../data/azkar.json");

const validateData = () => {
  if (!Array.isArray(azkarData) || azkarData.length === 0) {
    throw new Error("Azkar JSON must contain at least one record.");
  }

  const uniqueKeys = new Set();

  for (const item of azkarData) {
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
  console.log(`✅ ${azkarData.length} Azkar records found`);
};

const importAzkar = async () => {
  try {
    validateData();

    if (!process.env.MONGO_URI) {
      throw new Error("MONGO_URI is missing from .env");
    }

    await mongoose.connect(process.env.MONGO_URI);

    console.log("✅ MongoDB connected");

    for (const item of azkarData) {
      await Azkar.findOneAndUpdate(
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

    const count = await Azkar.countDocuments();

    console.log("====================================");
    console.log("✅ Azkar imported successfully");
    console.log(`✅ Records processed: ${azkarData.length}`);
    console.log(`✅ Records in collection: ${count}`);
    console.log("====================================");
  } catch (error) {
    console.error("❌ Azkar import failed");
    console.error(error.message);
    process.exitCode = 1;
  } finally {
    await mongoose.disconnect();
    console.log("🔌 MongoDB disconnected");
  }
};

importAzkar();