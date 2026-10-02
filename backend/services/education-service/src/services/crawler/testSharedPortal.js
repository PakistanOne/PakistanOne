// --------------------------------------------------
// SHARED PORTAL TEST
// --------------------------------------------------
//
// Tests whether central/shared portals are correctly
// identified before we use them for institute data.
//
// NO MongoDB.
// NO crawling.
// NO updates.
// --------------------------------------------------

const SHARED_PORTAL_HOSTNAMES = new Set([
  'hed.gkp.pk',
  'biseatd.edu.pk'
]);


const getWebsiteHostname = (website) => {

  if (
    !website ||
    typeof website !== 'string'
  ) {
    return '';
  }

  let parseableUrl =
    website.trim().toLowerCase();

  if (
    !parseableUrl.startsWith('http://') &&
    !parseableUrl.startsWith('https://')
  ) {
    parseableUrl =
      `https://${parseableUrl}`;
  }

  try {

    const parsed =
      new URL(parseableUrl);

    let hostname =
      parsed.hostname.toLowerCase();

    if (
      hostname.startsWith('www.')
    ) {
      hostname =
        hostname.substring(4);
    }

    return hostname;

  } catch (error) {

    return '';

  }
};


const isSharedPortal = (website) => {

  const hostname =
    getWebsiteHostname(website);

  if (!hostname) {
    return false;
  }

  return Array
    .from(SHARED_PORTAL_HOSTNAMES)
    .some(
      (portalHostname) =>
        hostname === portalHostname ||
        hostname.endsWith(
          `.${portalHostname}`
        )
    );
};


// --------------------------------------------------
// TEST CASES
// --------------------------------------------------

const testWebsites = [

  'https://hed.gkp.pk',

  'https://hed.gkp.pk/',

  'http://www.hed.gkp.pk',

  'https://biseatd.edu.pk',

  'https://aust.edu.pk',

  'https://admissions.hu.edu.pk'

];


console.log(
  '======================================'
);

console.log(
  'SHARED PORTAL TEST STARTED'
);

console.log(
  '======================================\n'
);


testWebsites.forEach(
  (website) => {

    const hostname =
      getWebsiteHostname(
        website
      );

    const shared =
      isSharedPortal(
        website
      );

    console.log(
      `Website: ${website}`
    );

    console.log(
      `Hostname: ${hostname}`
    );

    console.log(
      `Shared portal: ${shared ? 'YES' : 'NO'}`
    );

    console.log(
      '--------------------------------------'
    );

  }
);


console.log(
  '\n======================================'
);

console.log(
  'SHARED PORTAL TEST FINISHED'
);

console.log(
  '======================================'
);