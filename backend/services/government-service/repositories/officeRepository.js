const GovernmentOffice = require('../models/GovernmentOffice');

class OfficeRepository {
  constructor(model = GovernmentOffice) { this.model = model; }

  findByServiceCapability(serviceId) {
    return this.model.find({ servicesSupported: serviceId, active: { $ne: false } });
  }

  findAll() { return this.model.find({}); }

  findById(id) { return this.model.findById(id); }
}

const repository = new OfficeRepository();
module.exports = {
  OfficeRepository,
  repository,
  findByServiceCapability: repository.findByServiceCapability.bind(repository),
  findAll: repository.findAll.bind(repository),
  findById: repository.findById.bind(repository),
};
