const axios = require('axios');

class TestAlRasheedFallbackSources {
  sources = [
    'https://www.google.com/search?q=%22Al+Rasheed+Hospital+%26+Kidney+Center%22+Abbottabad',
    'https://www.google.com/search?q=%22Al+Rasheed+Hospital%22+%22Main+Mansehra+Road%22+Abbottabad'
  ];

  async checkSource(url) {
    try {
      const response = await axios.get(url, {
        timeout: 15000,
        headers: {
          'User-Agent':
            'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/120 Safari/537.36',
          'Accept-Language': 'en-US,en;q=0.9'
        }
      });

      console.log('\nSOURCE ACCESSIBLE');
      console.log('Status:', response.status);
      console.log('URL:', url);

      const html = String(response.data || '');

      const links = [
        ...html.matchAll(
          /https?:\/\/[^"'&<>\s]+/g
        )
      ].map(match => match[0]);

      const relevant = [
        ...new Set(
          links.filter(link => {
            const lower = link.toLowerCase();

            return (
              (
                lower.includes('rasheed') ||
                lower.includes('hospital')
              ) &&
              !lower.includes('google.com')
            );
          })
        )
      ];

      console.log('\nPossible external sources:');

      if (!relevant.length) {
        console.log('None discovered.');
      } else {
        relevant
          .slice(0, 20)
          .forEach(link => console.log(link));
      }

    } catch (error) {
      console.log('\nSOURCE FAILED');
      console.log('URL:', url);
      console.log(
        'Error:',
        error.code || error.message
      );
    }
  }

  async run() {
    console.log(
      '======================================'
    );
    console.log(
      'AL RASHEED FALLBACK SOURCE DISCOVERY'
    );
    console.log(
      '======================================'
    );

    for (const source of this.sources) {
      await this.checkSource(source);
    }

    console.log(
      '\n======================================'
    );
    console.log(
      'DISCOVERY FINISHED'
    );
    console.log(
      '======================================'
    );

    console.log(
      '\nMongoDB was NOT changed.'
    );
  }
}

const instance = new TestAlRasheedFallbackSources();

instance.run();
