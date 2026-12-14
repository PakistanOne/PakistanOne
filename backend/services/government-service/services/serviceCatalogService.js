const serviceRepository = require('../repositories/serviceRepository');
const snapshotResolver = require('./serviceSnapshotResolver');

class ServiceNotFoundError extends Error {
  constructor() {
    super('Government service not found.');
    this.name = 'ServiceNotFoundError';
  }
}

class ServiceCatalogService {
  constructor(repository = serviceRepository, resolver = snapshotResolver) {
    this.serviceRepository = repository;
    this.snapshotResolver = resolver;
  }

  async listServices({ category, search } = {}) {
    const filters = {};
    if (category) filters.category = category;
    if (search) {
      const pattern = search.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
      filters.$or = [
        { title: { $regex: pattern, $options: 'i' } },
        { tags: { $regex: pattern, $options: 'i' } },
        { category: { $regex: pattern, $options: 'i' } },
        { department: { $regex: pattern, $options: 'i' } },
        { shortDescription: { $regex: pattern, $options: 'i' } },
        { description: { $regex: pattern, $options: 'i' } },
        { serviceId: { $regex: pattern, $options: 'i' } },
      ];
    }
    return this.snapshotResolver.resolveServices(await this.serviceRepository.findAll(filters));
  }

  async getServiceById(serviceId) {
    const service = await this.serviceRepository.findByServiceId(serviceId);
    if (!service) throw new ServiceNotFoundError();
    return (await this.snapshotResolver.resolveServices([service]))[0];
  }
}

const serviceCatalogService = new ServiceCatalogService();
module.exports = {
  ServiceCatalogService,
  ServiceNotFoundError,
  serviceCatalogService,
  listServices: serviceCatalogService.listServices.bind(serviceCatalogService),
  getServiceById: serviceCatalogService.getServiceById.bind(serviceCatalogService),
};
