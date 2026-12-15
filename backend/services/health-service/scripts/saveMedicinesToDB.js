require("dotenv").config();
const mongoose = require("mongoose");
const connectDB = require("../config/db");
const Medicine = require("../models/Medicine");
const MedicineCrawler = require("../crawlers/MedicineCrawler");

class SaveMedicinesToDB {
  connectDB = connectDB;
  Medicine = Medicine;
  MedicineCrawler = MedicineCrawler;

  flattenCrawlerResults(results) {
    const medicines = [];

    for (const [formula, products] of Object.entries(results)) {
      for (const product of products) {
        medicines.push({
          ...product,
          formula: product.formula || formula,
        });
      }
    }

    return medicines;
  }

  async saveMedicines(medicines) {
    let inserted = 0;
    let updated = 0;
    let failed = 0;

    console.log("\n========================================");
    console.log("SAVING MEDICINES TO MONGODB");
    console.log("========================================");
    console.log(`Products received: ${medicines.length}\n`);

    for (const medicine of medicines) {
      try {
        const filter = {
          registrationNumber: medicine.registrationNumber,
          packSize: medicine.packSize || null,
        };

        const update = {
          $set: {
            formula: medicine.formula,
            productName: medicine.productName,
            registrationNumber: medicine.registrationNumber,

            manufacturer: medicine.manufacturer || null,
            category: medicine.category || null,
            packSize: medicine.packSize || null,

            price:
              typeof medicine.price === "number"
                ? medicine.price
                : null,

            priceText: medicine.priceText || null,
            effectiveFrom: medicine.effectiveFrom || null,

            source:
              medicine.source || "DRAP PharmaPrice Index",

            sourceUrl: medicine.sourceUrl || null,

            crawledAt: medicine.crawledAt
              ? new Date(medicine.crawledAt)
              : new Date(),
          },

          $setOnInsert: {
            barcode: null,
          },
        };

        const result = await this.Medicine.updateOne(
          filter,
          update,
          {
            upsert: true,
          }
        );

        if (result.upsertedCount > 0) {
          inserted += 1;

          console.log(
            `✓ INSERTED: ${medicine.productName}`
          );
        } else {
          updated += 1;

          console.log(
            `↻ UPDATED: ${medicine.productName}`
          );
        }
      } catch (error) {
        failed += 1;

        console.error(
          `✗ FAILED: ${medicine.productName}`
        );

        console.error(`  ${error.message}`);
      }
    }

    return {
      inserted,
      updated,
      failed,
    };
  }

  async main() {
    try {
      console.log("\n========================================");
      console.log("MEDICINE DATABASE IMPORT");
      console.log("========================================\n");

      // Use the existing Health Service database connection.
      // This also applies the DNS_SERVERS configuration from config/db.js.
      await this.connectDB();

      console.log("\nStarting DRAP medicine crawler...\n");

      const crawler = new this.MedicineCrawler();

      const results = await crawler.crawlAll({
        maxPages: 1078,
      });

      const medicines = this.flattenCrawlerResults(results);

      console.log("\n========================================");
      console.log("CRAWLER COMPLETE");
      console.log("========================================");
      console.log(
        `Total products collected: ${medicines.length}`
      );

      if (medicines.length === 0) {
        console.log(
          "\nNo medicines were collected. Nothing will be saved."
        );

        return;
      }

      const summary = await this.saveMedicines(medicines);

      console.log("\n========================================");
      console.log("DATABASE IMPORT COMPLETE");
      console.log("========================================");

      console.log(`Total products: ${medicines.length}`);
      console.log(`Inserted: ${summary.inserted}`);
      console.log(`Updated: ${summary.updated}`);
      console.log(`Failed: ${summary.failed}`);

      console.log("========================================\n");
    } catch (error) {
      console.error("\nMedicine import failed:");
      console.error("Name:", error.name);
      console.error("Message:", error.message);

      process.exitCode = 1;
    } finally {
      try {
        await mongoose.disconnect();
        console.log("MongoDB disconnected.");
      } catch (error) {
        console.error(
          "Error while disconnecting MongoDB:",
          error.message
        );
      }
    }
  }
}

const instance = new SaveMedicinesToDB();

instance.main();
