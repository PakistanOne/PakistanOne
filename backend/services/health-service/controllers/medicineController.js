const Medicine = require('../models/Medicine');

// Search medicines from our own MongoDB database
async function searchMedicines(req, res) {
  try {
    const query = String(req.query.q || '').trim();

    if (!query) {
      return res.status(400).json({
        success: false,
        message: 'Please enter a medicine name or formula.',
      });
    }

    const escapedQuery = query.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');

    const medicines = await Medicine.find({
      $or: [
        {
          formula: {
            $regex: escapedQuery,
            $options: 'i',
          },
        },
        {
          productName: {
            $regex: escapedQuery,
            $options: 'i',
          },
        },
        {
          manufacturer: {
            $regex: escapedQuery,
            $options: 'i',
          },
        },
      ],
    })
      .sort({
        formula: 1,
        price: 1,
      })
      .lean();

    return res.status(200).json({
      success: true,
      search: query,
      count: medicines.length,
      medicines,
    });
  } catch (error) {
    console.error('Medicine search error:', error);

    return res.status(500).json({
      success: false,
      message: 'Unable to search medicines.',
    });
  }
}

// Find one medicine by barcode
async function getMedicineByBarcode(req, res) {
  try {
    const barcode = String(req.params.barcode || '').trim();

    if (!barcode) {
      return res.status(400).json({
        success: false,
        message: 'Barcode is required.',
      });
    }

    const medicine = await Medicine.findOne({
      barcode: barcode,
    }).lean();

    if (!medicine) {
      return res.status(404).json({
        success: false,
        message: 'No medicine found for this barcode.',
      });
    }

    return res.status(200).json({
      success: true,
      medicine,
    });
  } catch (error) {
    console.error('Barcode medicine lookup error:', error);

    return res.status(500).json({
      success: false,
      message: 'Unable to find medicine by barcode.',
    });
  }
}

module.exports = {
  searchMedicines,
  getMedicineByBarcode,
};