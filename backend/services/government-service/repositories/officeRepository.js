const GovernmentOffice = require('../models/GovernmentOffice');

const findByServiceCapability = (serviceId) =>
  GovernmentOffice.find({ servicesSupported: serviceId });

const findAll = () => GovernmentOffice.find({});

module.exports = { findByServiceCapability, findAll };
