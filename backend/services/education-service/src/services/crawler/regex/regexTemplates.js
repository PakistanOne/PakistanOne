

class RegexTemplates {
  // GENERIC EDUCATION REGEX TEMPLATES
  //
  // These templates describe WHAT information
  // our education crawler should look for.
  //
  // IMPORTANT:
  //
  // These are GENERIC patterns.
  // They are not specifically tied to AUST,
  // Hazara, COMSATS, or any other institution.
  //
  // As we test more websites, we can add more
  // wording variations here.
  regexTemplates = {


    // ------------------------------------------------
    // EMAIL
    // ------------------------------------------------

    email: [
      /\b[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}\b/i
    ],


    // ------------------------------------------------
    // PHONE / CONTACT NUMBER
    // ------------------------------------------------
    //
    // Examples:
    //
    // Phone: 0997-414190
    // Admission Office: 0992811720
    // Contact: +92-310-5345345
    // For Information & Guidance: 0997-414543
    //
    // ------------------------------------------------

    phone: [
      /(?:admission\s+office|admissions?\s+office|phone|contact|tel|telephone|call\s+us)[^0-9+]*(\+?92[\s-]?\d{2,3}[\s-]?\d{6,8})/i,

      /(?:admission\s+office|admissions?\s+office|phone|contact|tel|telephone|call\s+us)[^0-9]*(0\d{2,4}[\s-]?\d{5,8})/i,

      /(?:for\s+information(?:\s*&\s*guidance)?)[^0-9+]*(\+?92[\s-]?\d{2,3}[\s-]?\d{6,8})/i,

      /(?:for\s+information(?:\s*&\s*guidance)?)[^0-9]*(0\d{2,4}[\s-]?\d{5,8})/i
    ],


    // ------------------------------------------------
    // ADMISSION STATUS
    // ------------------------------------------------
    //
    // Examples:
    //
    // Admission open, Fall 2026
    // Admissions Open
    // Admissions are open
    // Admissions are now open
    // Applications are open
    // Admission is now open
    //
    // We capture only:
    //
    // open
    //
    // NOT:
    //
    // Fall 2026
    //
    // because Fall 2026 is a semester/session,
    // not an admission opening date.
    // ------------------------------------------------

    admissionStatus: [
      /admissions?\s+(?:are\s+|is\s+|now\s+|are\s+now\s+)?(open)\b/i,

      /applications?\s+(?:are\s+|is\s+|now\s+|are\s+now\s+)?(open)\b/i
    ],


    // ------------------------------------------------
    // APPLICATION / ADMISSION DEADLINE
    // ------------------------------------------------
    //
    // Examples:
    //
    // Last Date to Apply: 15 October 2026
    // Last Date to Apply: 31st July 2026
    // Application Deadline: October 15, 2026
    // Admission Deadline: 15/10/2026
    //
    // IMPORTANT:
    //
    // These patterns try to capture the DATE rather
    // than the whole paragraph following the label.
    //
    // The validator will perform the final safety
    // check before accepting the value.
    // ------------------------------------------------

    admissionDeadline: [

      // 31st July 2026
      // 31 July 2026
      /(?:last\s+date\s+to\s+apply|last\s+date\s+for\s+application|application\s+deadline|admission\s+deadline|admissions?\s+close(?:s)?(?:\s+on)?)[\s:–-]*(\d{1,2}(?:st|nd|rd|th)?\s+(?:January|February|March|April|May|June|July|August|September|October|November|December)[,\s]+\d{4})/i,

      // July 31st, 2026
      // July 31, 2026
      /(?:last\s+date\s+to\s+apply|last\s+date\s+for\s+application|application\s+deadline|admission\s+deadline|admissions?\s+close(?:s)?(?:\s+on)?)[\s:–-]*((?:January|February|March|April|May|June|July|August|September|October|November|December)\s+\d{1,2}(?:st|nd|rd|th)?[,]?\s+\d{4})/i,

      // 31/07/2026
      // 31-07-2026
      // 31.07.2026
      /(?:last\s+date\s+to\s+apply|last\s+date\s+for\s+application|application\s+deadline|admission\s+deadline|admissions?\s+close(?:s)?(?:\s+on)?)[\s:–-]*(\d{1,2}[\/.-]\d{1,2}[\/.-]\d{4})/i,

      // Fallbacks for unusual but potentially valid
      // date wording. Validator must approve these.

      /(?:last\s+date\s+to\s+apply)[\s:–-]*([^\n.]+)/i,

      /(?:last\s+date\s+for\s+application)[\s:–-]*([^\n.]+)/i,

      /(?:application\s+deadline)[\s:–-]*([^\n.]+)/i,

      /(?:admission\s+deadline)[\s:–-]*([^\n.]+)/i,

      /(?:admissions?\s+close(?:s)?(?:\s+on)?)[\s:–-]*([^\n.]+)/i
    ],


    // ------------------------------------------------
    // ADMISSION OPEN DATE
    // ------------------------------------------------
    //
    // IMPORTANT:
    //
    // We do NOT treat:
    //
    // "Admission open, Fall 2026"
    //
    // or:
    //
    // "Admissions Open for Fall Semester 2026"
    //
    // as an admissionOpenDate.
    //
    // Those phrases indicate admission STATUS/session,
    // not necessarily the date admissions opened.
    //
    // This field should only be extracted when
    // wording indicates an ACTUAL DATE.
    //
    // Examples:
    //
    // Admissions open from 15 September 2026
    // Applications open on October 1, 2026
    //
    // ------------------------------------------------

    admissionOpenDate: [
      /(?:admissions?\s+open\s+from)[\s:–-]*([^\n.]+)/i,

      /(?:admissions?\s+open\s+on)[\s:–-]*([^\n.]+)/i,

      /(?:applications?\s+open\s+from)[\s:–-]*([^\n.]+)/i,

      /(?:applications?\s+open\s+on)[\s:–-]*([^\n.]+)/i,

      /(?:admission\s+opening\s+date)[\s:–-]*([^\n.]+)/i,

      /(?:application\s+opening\s+date)[\s:–-]*([^\n.]+)/i
    ],


    // ------------------------------------------------
    // ENTRY / ADMISSION TEST DATE
    // ------------------------------------------------

    entryTestDate: [
      /(?:entry\s+test\s+date)[\s:–-]*([^\n.]+)/i,

      /(?:admission\s+test\s+date)[\s:–-]*([^\n.]+)/i,

      /(?:entrance\s+test\s+date)[\s:–-]*([^\n.]+)/i,

      /(?:entry\s+test\s+on)[\s:–-]*([^\n.]+)/i,

      /(?:admission\s+test\s+on)[\s:–-]*([^\n.]+)/i
    ],


    // ------------------------------------------------
    // FEE
    // ------------------------------------------------
    //
    // We require wording related to fees followed
    // by something resembling an actual monetary
    // amount.
    //
    // Examples:
    //
    // Tuition Fee: Rs. 50,000
    // Semester Fee: PKR 75,000
    // Admission Fee Rs 20,000
    //
    // IMPORTANT:
    //
    // "50% Scholarship on Tuition Fee"
    //
    // is NOT a tuition fee amount. That belongs to
    // the scholarship extractor below.
    // ------------------------------------------------

    fee: [
      /(?:tuition\s+fee|semester\s+fee|admission\s+fee|initial\s+deposit\s+fee)[\s:–-]*(?:is\s+)?((?:PKR|Rs\.?|Rupees?)\s*[\d,]+)/i,

      /(?:tuition\s+fee|semester\s+fee|admission\s+fee|initial\s+deposit\s+fee)[\s:–-]*([\d]{1,3}(?:,\d{3})+)/i
    ],


    // ------------------------------------------------
    // SCHOLARSHIP
    // ------------------------------------------------
    //
    // Examples:
    //
    // Merit-Based Scholarships Available
    // Need-Based Scholarships Available
    // Merit & Need-Based Scholarships
    // Merit and Need Based Scholarships
    // Financial Assistance Opportunities
    // Financial Aid Available
    //
    // Percentage scholarship examples:
    //
    // 50% Scholarship on Tuition Fee
    // 50% Scholarship on Tuition Fee Available
    // 50% Scholarship on Tuition Fee Available in
    // Selected Programs
    //
    // The percentage-specific patterns are placed
    // BEFORE generic scholarship patterns so useful
    // quantitative information is preferred.
    // ------------------------------------------------

    scholarship: [

      // ------------------------------------------------
      // PERCENTAGE SCHOLARSHIP
      // ------------------------------------------------

      /(\d{1,3}%\s+scholarships?\s+on\s+tuition\s+fee\s+available\s+in\s+selected\s+programs)/i,

      /(\d{1,3}%\s+scholarships?\s+on\s+tuition\s+fee\s+available)/i,

      /(\d{1,3}%\s+scholarships?\s+on\s+tuition\s+fee)/i,

      /(\d{1,3}%\s+(?:tuition\s+fee\s+)?scholarships?\s+available)/i,


      // ------------------------------------------------
      // MERIT + NEED COMBINED
      // ------------------------------------------------

      /(merit\s*(?:&|and)\s*need[-\s]+based\s+scholarships?(?:\s+available)?)/i,

      /(merit[-\s]+and[-\s]+need[-\s]+based\s+scholarships?(?:\s+available)?)/i,


      // ------------------------------------------------
      // MERIT
      // ------------------------------------------------

      /(merit[-\s]+based\s+scholarships?\s+available)/i,

      /(merit[-\s]+scholarships?\s+available)/i,


      // ------------------------------------------------
      // NEED BASED
      // ------------------------------------------------

      /(need[-\s]+based\s+scholarships?\s+available)/i,

      /(need[-\s]+based\s+scholarships?)/i,


      // ------------------------------------------------
      // FINANCIAL ASSISTANCE
      // ------------------------------------------------

      /(financial\s+assistance\s+opportunities)/i,

      /(financial\s+assistance\s+available)/i,

      /(financial\s+aid\s+available)/i
    ]
  };


}

const instance = new RegexTemplates();

module.exports = {
  regexTemplates: instance.regexTemplates,
};
