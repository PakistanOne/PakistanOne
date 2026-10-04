const serviceCatalogService = require('../services/serviceCatalogService');
const { getRequirements } = require('../services/applicationRequirements');

const listServices = async (req, res) => {
  const { category, search } = req.query;
  if ([category, search].some((value) => value !== undefined && typeof value !== 'string')) {
    return res.status(400).json({ success: false, message: 'category and search must be strings.' });
  }
  try {
    const services = await serviceCatalogService.listServices({ category, search });
    return res.json({ success: true, data: services });
  } catch (error) {
    console.error('Catalog list failed:', error.message);
    return res.status(500).json({ success: false, message: 'Unable to load government services.' });
  }
};

const getServiceById = async (req, res) => {
  try {
    const service = await serviceCatalogService.getServiceById(req.params.serviceId);
    return res.json({ success: true, data: service });
  } catch (error) {
    if (error instanceof serviceCatalogService.ServiceNotFoundError) {
      return res.status(404).json({ success: false, message: error.message });
    }
    console.error('Catalog lookup failed:', error.message);
    return res.status(500).json({ success: false, message: 'Unable to load government service.' });
  }
};

const getApplicationRequirements = (req, res) =>
  res.json({ success: true, data: getRequirements(req.params.serviceId) });

module.exports = { listServices, getServiceById, getApplicationRequirements };
