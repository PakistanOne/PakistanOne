const express = require('express');
const { NearbyNewsService } = require('../services/nearbyNews');

class NewsRoutes {
  constructor({
    expressLibrary = express,
    newsService = new NearbyNewsService(),
  } = {}) {
    this.express = expressLibrary;
    this.newsService = newsService;
    this.router = this.registerRoutes();
  }

  registerRoutes() {
    const router = this.express.Router();
    router.post('/', this.newsService.getArticles);
    router.post('/preview', this.newsService.getPreview);
    return router;
  }
}

function createNewsRouter(options = {}) {
  return new NewsRoutes({
    newsService: new NearbyNewsService(options),
  }).router;
}

const newsRoutes = new NewsRoutes();

module.exports = newsRoutes.router;
module.exports.NewsRoutes = NewsRoutes;
module.exports.newsRoutes = newsRoutes;
module.exports.createNewsRouter = createNewsRouter;
