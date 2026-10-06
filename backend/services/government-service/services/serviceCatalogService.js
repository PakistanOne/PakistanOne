const serviceRepository = require('../repositories/serviceRepository');
const { resolveServices } = require('./serviceSnapshotResolver');

class ServiceNotFoundError extends Error {
  constructor() {
    super('Government service not found.');
    this.name = 'ServiceNotFoundError';
  }
}

const listServices = async ({ category, search } = {}) => {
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
  return resolveServices(await serviceRepository.findAll(filters));
};

const getServiceById = async (serviceId) => {
  const service = await serviceRepository.findByServiceId(serviceId);
  if (!service) throw new ServiceNotFoundError();
  return (await resolveServices([service]))[0];
};

module.exports = { listServices, getServiceById, ServiceNotFoundError };
