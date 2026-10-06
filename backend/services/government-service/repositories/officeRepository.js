const GovernmentOffice = require('../models/GovernmentOffice');

const findByServiceCapability = (serviceId) =>
  GovernmentOffice.find({ servicesSupported: serviceId, active: { $ne: false } });

const findAll = () => GovernmentOffice.find({});

const findById = id => GovernmentOffice.findById(id);
module.exports = { findByServiceCapability, findAll, findById };
