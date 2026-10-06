// =====================================================
// HOSPITAL WEBSITE FALLBACKS
// =====================================================
//
// PURPOSE:
//
// Hospital names are discovered automatically from KPHCC.
//
// If automatic official-website discovery cannot find a
// website, this file provides ONLY the verified official
// website URL as a fallback.
//
// IMPORTANT:
//
// Hospital information such as phone, email, address,
// departments and services is NOT stored here.
//
// GenericHealthCrawler will extract that information
// automatically from the website.
// =====================================================


const hospitalWebsiteFallbacks = {

  // Abbottabad Medical Complex
  'abbottabad medical complex':
    'https://aimi.edu.pk/amc/',

  // Ayub Teaching Hospital
  'ayub teaching hospital abbottabad':
    'https://ath.gov.pk/',

  'ayub teaching hospital':
    'https://ath.gov.pk/',

  // Jinnah International Hospital
  'jinnah international hospital':
    'https://jinnahhosp.com/',

  // Bach Christian Hospital
  'bach christian hospital':
    'https://bachchristianhospital.com/',

  // Al Rasheed Hospital & Kidney Center
  'al rasheed hospital kidney center':
    'https://www.arh.com.pk/',

  'al rasheed hospital and kidney center':
    'https://www.arh.com.pk/',
};


// =====================================================
// NORMALIZE HOSPITAL NAME
// =====================================================

function normalizeHospitalName(name = '') {

  return String(name)

    .toLowerCase()

    .replace(/&/g, ' and ')

    .replace(
      /[^a-z0-9\s]/g,
      ' '
    )

    .replace(
      /\s+/g,
      ' '
    )

    .trim();
}


// =====================================================
// GET FALLBACK WEBSITE
// =====================================================

function getHospitalWebsiteFallback(
  hospitalName
) {

  const normalizedName =
    normalizeHospitalName(
      hospitalName
    );


  // Exact match first
  if (
    hospitalWebsiteFallbacks[
      normalizedName
    ]
  ) {

    return hospitalWebsiteFallbacks[
      normalizedName
    ];
  }


  // No verified fallback
  return null;
}


// =====================================================
// CHECK IF FALLBACK EXISTS
// =====================================================

function hasHospitalWebsiteFallback(
  hospitalName
) {

  return Boolean(
    getHospitalWebsiteFallback(
      hospitalName
    )
  );
}


// =====================================================
// EXPORT
// =====================================================

module.exports = {

  hospitalWebsiteFallbacks,

  normalizeHospitalName,

  getHospitalWebsiteFallback,

  hasHospitalWebsiteFallback,
};