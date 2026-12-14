const GovernmentService = require('../models/GovernmentService');

class ServiceRepository {
  constructor(model = GovernmentService) { this.model = model; }

  findAll(filters = {}) { return this.model.find(filters); }

  findByServiceId(serviceId) { return this.model.findOne({ serviceId }); }

  create(data) { return this.model.create(data); }

  search(query) {
    const pattern = query.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
    return this.model.find({
      $or: [
        { title: { $regex: pattern, $options: 'i' } },
        { tags: { $regex: pattern, $options: 'i' } },
      ],
    });
  }
}

const repository = new ServiceRepository();
module.exports = {
  ServiceRepository,
  repository,
  findAll: repository.findAll.bind(repository),
  findByServiceId: repository.findByServiceId.bind(repository),
  create: repository.create.bind(repository),
  search: repository.search.bind(repository),
};
