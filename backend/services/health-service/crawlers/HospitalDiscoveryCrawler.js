const axios = require('axios');
const cheerio = require('cheerio');

// =====================================================
// CONFIG
// =====================================================

const KPHCC_BASE_URL =
  'https://hcc.kp.gov.pk/licensed-hces/';

const REQUEST_TIMEOUT = 30000;

const REQUEST_HEADERS = {
  'User-Agent':
    'PakistanOneHealthCrawler/1.0 (student project)',
  Accept: 'text/html,application/xhtml+xml',
  'Accept-Language': 'en-US,en;q=0.9',
};

// Safety limit only.
// Crawler stops earlier when no records are found.
const MAX_PAGES = 100;


// =====================================================
// HELPERS
// =====================================================

function cleanText(value) {
  return String(value || '')
    .replace(/\s+/g, ' ')
    .trim();
}

function normalizeText(value) {
  return cleanText(value)
    .toLowerCase()
    .replace(/&amp;/g, ' and ')
    .replace(/&/g, ' and ')
    .replace(/[^a-z0-9\s]/g, ' ')
    .replace(/\s+/g, ' ')
    .trim();
}

function slugify(value) {
  return normalizeText(value)
    .replace(/\s+/g, '-');
}

function parseBeds(value) {
  const cleaned = cleanText(value);

  if (!cleaned) {
    return null;
  }

  const match = cleaned.match(/\d+/);

  if (!match) {
    return null;
  }

  return Number(match[0]);
}


// =====================================================
// FETCH PAGE
// =====================================================

async function fetchPage(url) {
  try {
    console.log(`Checking KPHCC: ${url}`);

    const response = await axios.get(url, {
      timeout: REQUEST_TIMEOUT,
      headers: REQUEST_HEADERS,
      maxRedirects: 5,
      responseType: 'text',
      validateStatus(status) {
        return status >= 200 && status < 400;
      },
    });

    return response.data;
  } catch (error) {
    console.warn(
      `Could not fetch ${url}: ${error.message}`
    );

    return null;
  }
}


// =====================================================
// DETECT TABLE COLUMNS
// =====================================================

function getColumnMap($) {
  const headers = [];

  $('table thead tr')
    .first()
    .find('th')
    .each((_, element) => {
      headers.push(
        normalizeText($(element).text())
      );
    });

  const findColumn = (...possibleNames) => {
    return headers.findIndex(header =>
      possibleNames.some(name =>
        header.includes(name)
      )
    );
  };

  return {
    licence:
      findColumn(
        'licence no',
        'license no'
      ),

    issueDate:
      findColumn(
        'issue date'
      ),

    expiryDate:
      findColumn(
        'expire date',
        'expiry date'
      ),

    category:
      findColumn(
        'hce category',
        'category'
      ),

    ownership:
      findColumn(
        'public private',
        'ownership'
      ),

    name:
      findColumn(
        'name of hce',
        'hce name'
      ),

    address:
      findColumn(
        'address'
      ),

    district:
      findColumn(
        'district'
      ),

    beds:
      findColumn(
        'no of beds',
        'beds'
      ),
  };
}


// =====================================================
// EXTRACT RECORDS FROM ONE PAGE
// =====================================================

function extractHospitalsFromPage(
  html,
  targetDistrict
) {
  const $ = cheerio.load(html);

  const columnMap = getColumnMap($);

  const hospitals = [];

  $('table tbody tr').each(
    (_, row) => {
      const cells = [];

      $(row)
        .find('td')
        .each((__, cell) => {
          cells.push(
            cleanText($(cell).text())
          );
        });

      if (!cells.length) {
        return;
      }

      const getValue = index => {
        if (
          index === undefined ||
          index === null ||
          index < 0 ||
          index >= cells.length
        ) {
          return '';
        }

        return cells[index];
      };

      const licenceNo =
        getValue(columnMap.licence);

      const issueDate =
        getValue(columnMap.issueDate);

      const expiryDate =
        getValue(columnMap.expiryDate);

      const category =
        getValue(columnMap.category);

      const ownership =
        getValue(columnMap.ownership);

      const name =
        getValue(columnMap.name);

      const address =
        getValue(columnMap.address);

      const district =
        getValue(columnMap.district);

      const beds =
        getValue(columnMap.beds);

      // -----------------------------------------------
      // We only want HCE Category = Hospital
      // -----------------------------------------------

      if (
        normalizeText(category) !==
        'hospital'
      ) {
        return;
      }

      // -----------------------------------------------
      // District must match requested district
      // -----------------------------------------------

      if (
        normalizeText(district) !==
        normalizeText(targetDistrict)
      ) {
        return;
      }

      if (!name) {
        return;
      }

      hospitals.push({
        facilityId:
          `${slugify(name)}-${slugify(district)}`,

        name,

        city: district,

        district,

        category: 'hospital',

        address:
          address || null,

        website: null,

        licenceNo:
          licenceNo || null,

        issueDate:
          issueDate || null,

        expiryDate:
          expiryDate || null,

        ownership:
          ownership || null,

        beds:
          parseBeds(beds),

        discoverySource:
          'KPHCC',

        discoverySourceUrl:
          KPHCC_BASE_URL,
      });
    }
  );

  return hospitals;
}


// =====================================================
// CHECK WHETHER PAGE HAS TABLE RECORDS
// =====================================================

function pageHasRows(html) {
  const $ = cheerio.load(html);

  return (
    $('table tbody tr').length > 0
  );
}


// =====================================================
// REMOVE DUPLICATES
// =====================================================

function removeDuplicates(hospitals) {
  const map = new Map();

  for (const hospital of hospitals) {
    const key =
      hospital.licenceNo ||
      hospital.facilityId;

    if (!map.has(key)) {
      map.set(key, hospital);
    }
  }

  return [...map.values()];
}


// =====================================================
// MAIN DISCOVERY
// =====================================================

async function discoverHospitalsByDistrict(
  district = 'Abbottabad'
) {
  console.log('');
  console.log(
    '======================================'
  );

  console.log(
    'KPHCC HOSPITAL DISCOVERY'
  );

  console.log(
    '======================================'
  );

  console.log(
    `District: ${district}`
  );

  console.log(
    'Hospital names/websites are NOT manually supplied.'
  );

  const discovered = [];

  let emptyPageCount = 0;

  for (
    let pageNumber = 1;
    pageNumber <= MAX_PAGES;
    pageNumber++
  ) {
    const pageUrl =
      pageNumber === 1
        ? KPHCC_BASE_URL
        : `${KPHCC_BASE_URL}page/${pageNumber}/`;

    const html =
      await fetchPage(pageUrl);

    if (!html) {
      emptyPageCount++;

      if (emptyPageCount >= 3) {
        console.log(
          'Stopping after repeated unavailable pages.'
        );

        break;
      }

      continue;
    }

    if (!pageHasRows(html)) {
      console.log(
        `No table records on page ${pageNumber}.`
      );

      console.log(
        'Reached end of KPHCC listing.'
      );

      break;
    }

    emptyPageCount = 0;

    const hospitals =
      extractHospitalsFromPage(
        html,
        district
      );

    if (hospitals.length > 0) {
      console.log(
        `Found ${hospitals.length} ${district} hospital(s) on page ${pageNumber}.`
      );

      discovered.push(
        ...hospitals
      );
    }
  }

  const uniqueHospitals =
    removeDuplicates(discovered);

  console.log('');
  console.log(
    '======================================'
  );

  console.log(
    'DISCOVERY COMPLETED'
  );

  console.log(
    '======================================'
  );

  console.log(
    `Hospitals discovered: ${uniqueHospitals.length}`
  );

  uniqueHospitals.forEach(
    (hospital, index) => {
      console.log('');
      console.log(
        `${index + 1}. ${hospital.name}`
      );

      console.log(
        `   Address: ${hospital.address || 'Not published'}`
      );

      console.log(
        `   Licence: ${hospital.licenceNo || 'Not published'}`
      );

      console.log(
        `   Beds: ${hospital.beds ?? 'Not published'}`
      );
    }
  );

  return uniqueHospitals;
}


// =====================================================
// ABBOTTABAD HELPER
// =====================================================

async function discoverAbbottabadHospitals() {
  return discoverHospitalsByDistrict(
    'Abbottabad'
  );
}


// =====================================================
// EXPORT
// =====================================================

module.exports = {
  discoverHospitalsByDistrict,
  discoverAbbottabadHospitals,
};