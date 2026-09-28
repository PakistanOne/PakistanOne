const serviceRepository = require('../repositories/serviceRepository');

class ServiceNotFoundError extends Error {
  constructor() {
    super('Government service not found.');
    this.name = 'ServiceNotFoundError';
  }
}

const listServices = ({ category, search } = {}) => {
  const filters = {};
  if (category) filters.category = category;
  if (search) {
    const pattern = search.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
    filters.$or = [
      { title: { $regex: pattern, $options: 'i' } },
      { tags: { $regex: pattern, $options: 'i' } },
    ];
  }
  return serviceRepository.findAll(filters);
};

const getServiceById = async (serviceId) => {
  const service = await serviceRepository.findByServiceId(serviceId);
  if (!service) throw new ServiceNotFoundError();
  return service;
};

module.exports = { listServices, getServiceById, ServiceNotFoundError };
