const express = require("express");

const {
  getAllAzkar,
  getAzkarCategories,
  getAzkarByCategory,
  getSingleAzkar,
} = require("../controllers/azkarController");

const router = express.Router();

router.get("/", getAllAzkar);

router.get("/categories", getAzkarCategories);

router.get(
  "/category/:category",
  getAzkarByCategory
);

router.get(
  "/category/:category/:order",
  getSingleAzkar
);

module.exports = router;