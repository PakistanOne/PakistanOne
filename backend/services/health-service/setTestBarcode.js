require("dotenv").config();
const dns = require("dns");
dns.setServers(["8.8.8.8", "8.8.4.4"]);
const mongoose = require("mongoose");
const Medicine = require("./models/Medicine");

class SetTestBarcode {
  Medicine = Medicine;

  async setTestBarcode() {
    try {
      await mongoose.connect(process.env.MONGO_URI);
      console.log("MongoDB connected");

      const medicine = await this.Medicine.findOneAndUpdate(
        {
          registrationNumber: "073689",
          packSize: "1 Vial",
        },
        {
          $set: {
           barcode: "5901234123457",
          },
        },
        {
          new: true,
        }
      );

      if (!medicine) {
        console.log("Medicine not found");
      } else {
        console.log("Barcode added successfully!");
        console.log("Product:", medicine.productName);
        console.log("Registration Number:", medicine.registrationNumber);
        console.log("Barcode:", medicine.barcode);
      }
    } catch (error) {
      console.error("Error:", error.message);
    } finally {
      await mongoose.disconnect();
    }
  }
}

const instance = new SetTestBarcode();

instance.setTestBarcode();
