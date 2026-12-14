require('dotenv').config();
const express = require('express');
const newsRoutes = require('./src/routes/newsRoutes');

class NewsServer {
  constructor({
    expressLibrary = express,
    newsRouter = newsRoutes,
    environment = process.env,
  } = {}) {
    this.express = expressLibrary;
    this.newsRoutes = newsRouter;
    this.environment = environment;
    this.app = this.createApp();
  }

  createApp() {
    const app = this.express();
    app.get('/', this.healthCheck.bind(this));
    app.use(
      '/api/news/nearby',
      this.express.json({ limit: '2kb' }),
      this.newsRoutes,
    );
    return app;
  }

  healthCheck(_req, res) {
    return res.send('News API is running...');
  }

  start() {
    const port = this.environment.PORT || 5009;
    return this.app.listen(port, () => {
      console.log(`News service running on port ${port}`);
    });
  }
}

const newsServer = new NewsServer();

if (require.main === module) {
  newsServer.start();
}

module.exports = newsServer.app;
module.exports.NewsServer = NewsServer;
module.exports.newsServer = newsServer;
