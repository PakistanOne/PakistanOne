const serviceCatalogService = require('../services/serviceCatalogService');
const applicationRequirements = require('../services/applicationRequirements');

class ServiceController {
  constructor(catalogService = serviceCatalogService, requirements = applicationRequirements) {
    this.serviceCatalogService = catalogService;
    this.applicationRequirements = requirements;
  }

  async listServices(req, res) {
    const { category, search } = req.query;
    if ([category, search].some((value) => value !== undefined && typeof value !== 'string')) {
      return res.status(400).json({ success: false, message: 'category and search must be strings.' });
    }
    try {
      const services = await this.serviceCatalogService.listServices({ category, search });
      return res.json({ success: true, data: services });
    } catch (error) {
      console.error('Catalog list failed:', error.message);
      return res.status(500).json({ success: false, message: 'Unable to load government services.' });
    }
  }

  async getServiceById(req, res) {
    try {
      const service = await this.serviceCatalogService.getServiceById(req.params.serviceId);
      return res.json({ success: true, data: service });
    } catch (error) {
      if (error instanceof this.serviceCatalogService.ServiceNotFoundError) {
        return res.status(404).json({ success: false, message: error.message });
      }
      console.error('Catalog lookup failed:', error.message);
      return res.status(500).json({ success: false, message: 'Unable to load government service.' });
    }
  }

  getApplicationRequirements(req, res) {
    return res.json({
      success: true,
      data: this.applicationRequirements.getRequirements(req.params.serviceId),
    });
  }
}

const serviceController = new ServiceController();
module.exports = {
  ServiceController,
  serviceController,
  listServices: serviceController.listServices.bind(serviceController),
  getServiceById: serviceController.getServiceById.bind(serviceController),
  getApplicationRequirements: serviceController.getApplicationRequirements.bind(serviceController),
};
