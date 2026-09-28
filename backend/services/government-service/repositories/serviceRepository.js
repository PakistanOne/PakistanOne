const GovernmentService = require('../models/GovernmentService');

const findAll = (filters = {}) => GovernmentService.find(filters);

const findByServiceId = (serviceId) => GovernmentService.findOne({ serviceId });

const create = (data) => GovernmentService.create(data);

const search = (query) => {
  const pattern = query.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
  return GovernmentService.find({
    $or: [
      { title: { $regex: pattern, $options: 'i' } },
      { tags: { $regex: pattern, $options: 'i' } },
    ],
  });
};

module.exports = { findAll, findByServiceId, create, search };
