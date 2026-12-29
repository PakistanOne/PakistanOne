import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:pakistanone/core/localization/app_urdu_catalog.g.dart';

/// Application localization with English source strings as stable keys.
///
/// Keeping the English copy as the key lets older screens participate in
/// localization while the app is progressively moved to semantic keys.
class AppLocalizations {
  const AppLocalizations(this.locale);

  final Locale locale;

  static const supportedLocales = <Locale>[Locale('en'), Locale('ur')];

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static AppLocalizations of(BuildContext context) =>
      Localizations.of<AppLocalizations>(context, AppLocalizations) ??
      const AppLocalizations(Locale('en'));

  bool get isUrdu => locale.languageCode == 'ur';

  String translate(String source) {
    if (!isUrdu || source.trim().isEmpty) return source;
    return _urdu[source] ?? _translateParameterized(source) ?? source;
  }

  String? _translateParameterized(String source) {
    for (final entry in _patterns) {
      final match = entry.$1.firstMatch(source);
      if (match != null) return entry.$2(match);
    }
    return null;
  }

  static final Map<String, String> _urdu = {
    ...generatedUrduCatalog,
    'PakistanOne': 'پاکستان ون',
    'English': 'English',
    'Urdu (اردو)': 'اردو',
    'اردو': 'اردو',
    'Language': 'زبان',
    'Current language': 'موجودہ زبان',
    'Settings Screen': 'ترتیبات',
    'Settings': 'ترتیبات',
    'Save': 'محفوظ کریں',
    'Cancel': 'منسوخ کریں',
    'Close': 'بند کریں',
    'Done': 'مکمل',
    'Confirm': 'تصدیق کریں',
    'Continue': 'جاری رکھیں',
    'Back': 'واپس',
    'Next': 'اگلا',
    'Add': 'شامل کریں',
    'Edit': 'ترمیم کریں',
    'Delete': 'حذف کریں',
    'Remove': 'ہٹائیں',
    'Search': 'تلاش کریں',
    'Retry': 'دوبارہ کوشش کریں',
    'Try Again': 'دوبارہ کوشش کریں',
    'Submit': 'جمع کریں',
    'Apply': 'درخواست دیں',
    'Yes': 'ہاں',
    'No': 'نہیں',
    'Not now': 'ابھی نہیں',
    'Open': 'کھولیں',
    'View details': 'تفصیلات دیکھیں',
    'Details': 'تفصیلات',
    'History': 'تاریخچہ',
    'Profile': 'پروفائل',
    'Location': 'مقام',
    'Date': 'تاریخ',
    'Description': 'تفصیل',
    'Email': 'ای میل',
    'Website': 'ویب سائٹ',
    'Call': 'کال کریں',
    'Share': 'شیئر کریں',
    'Report': 'رپورٹ کریں',
    'Review': 'جائزہ',
    'Feedback': 'رائے',
    'Progress': 'پیش رفت',
    'Active': 'فعال',
    'Closed': 'بند',
    'Automatic': 'خودکار',
    'Manual': 'دستی',
    'Other': 'دیگر',
    'User': 'صارف',
    'You': 'آپ',
    'Secure': 'محفوظ',
    'Loading...': 'لوڈ ہو رہا ہے۔۔۔',
    'Thinking...': 'سوچ رہا ہے۔۔۔',
    'Coming soon': 'جلد آرہا ہے',
    'Error': 'خرابی',
    'Login': 'لاگ اِن',
    'Register': 'رجسٹر کریں',
    'Sign out': 'سائن آؤٹ',
    'Sign out?': 'سائن آؤٹ کریں؟',
    'Welcome back': 'خوش آمدید',
    'Forgot Password?': 'پاس ورڈ بھول گئے؟',
    'Remember Me': 'مجھے یاد رکھیں',
    'Already have an account?': 'پہلے سے اکاؤنٹ موجود ہے؟',
    "Don't have an account?": 'اکاؤنٹ نہیں ہے؟',
    'Remember your password?': 'پاس ورڈ یاد آگیا؟',
    'Sign in to continue to PakistanOne':
        'پاکستان ون جاری رکھنے کے لیے سائن اِن کریں',
    'Secure and private.': 'محفوظ اور نجی۔',
    'Encrypted and protected sign-in': 'محفوظ اور خفیہ سائن اِن',
    'Google Sign-In cancelled': 'گوگل سائن اِن منسوخ ہوگیا',
    'Google Sign-In successful!': 'گوگل سائن اِن کامیاب!',
    'One Nation, One App': 'ایک قوم، ایک ایپ',
    'One nation, one platform': 'ایک قوم، ایک پلیٹ فارم',
    'How can we help you today?': 'آج ہم آپ کی کیسے مدد کر سکتے ہیں؟',
    'Search PakistanOne': 'پاکستان ون میں تلاش کریں',
    'Search services, places...': 'خدمات اور مقامات تلاش کریں۔۔۔',
    'View All': 'سب دیکھیں',
    'View all': 'سب دیکھیں',
    'Quick Access': 'فوری رسائی',
    'Quick Actions': 'فوری اقدامات',
    'Saved Services': 'محفوظ خدمات',
    'No saved services yet': 'ابھی کوئی محفوظ خدمت نہیں',
    'Add Services': 'خدمات شامل کریں',
    'Add services': 'خدمات شامل کریں',
    'Save service': 'خدمت محفوظ کریں',
    'Remove from Quick Access': 'فوری رسائی سے ہٹائیں',
    'Government services': 'سرکاری خدمات',
    'Government Services': 'سرکاری خدمات',
    'GOVERNMENT PORTAL': 'سرکاری پورٹل',
    'Health services': 'صحت کی خدمات',
    'Health Services': 'صحت کی خدمات',
    'HEALTH PORTAL': 'صحت پورٹل',
    'Education services': 'تعلیمی خدمات',
    'Education Services': 'تعلیمی خدمات',
    'EDUCATION PORTAL': 'تعلیمی پورٹل',
    'Islamic services': 'اسلامی خدمات',
    'Bills & Payments': 'بل اور ادائیگیاں',
    'Bills and money': 'بل اور مالیات',
    'BILLS & MONEY': 'بل اور مالیات',
    'Alerts & Safety': 'اطلاعات اور حفاظت',
    'Emergency Contacts': 'ہنگامی رابطے',
    'Official helplines and your Safety Network':
        'سرکاری ہیلپ لائنز اور آپ کا حفاظتی نیٹ ورک',
    'Emergency SOS': 'ہنگامی ایس او ایس',
    'Safety Network': 'حفاظتی نیٹ ورک',
    'Nearby Alerts': 'قریبی اطلاعات',
    'Announcement': 'اعلان',
    'Delete announcement': 'اعلان حذف کریں',
    'This announcement will be removed from Alerts & Safety.':
        'یہ اعلان اطلاعات اور حفاظت سے ہٹا دیا جائے گا۔',
    'Map blank? Check your internet connection.':
        'اگر نقشہ نظر نہیں آ رہا تو اپنا انٹرنیٹ کنکشن چیک کریں۔',
    'My Activity': 'میری سرگرمی',
    'My posts': 'میری پوسٹس',
    'My responses': 'میرے جوابات',
    'No activity yet.': 'ابھی کوئی سرگرمی نہیں۔',
    'Load more': 'مزید لوڈ کریں',
    'Load more alerts': 'مزید اطلاعات لوڈ کریں',
    'Push notifications': 'پش نوٹیفکیشنز',
    'Saved Places': 'محفوظ مقامات',
    'No saved places': 'کوئی محفوظ مقام نہیں',
    'Add place': 'مقام شامل کریں',
    'Use current location': 'موجودہ مقام استعمال کریں',
    'Location Settings': 'مقام کی ترتیبات',
    'Location is turned off': 'مقام بند ہے',
    'Open Settings': 'ترتیبات کھولیں',
    'Enable Location': 'مقام فعال کریں',
    'Use location for nearby alerts': 'قریبی اطلاعات کے لیے مقام استعمال کریں',
    'Search this area': 'اس علاقے میں تلاش کریں',
    'Search this area again': 'اس علاقے میں دوبارہ تلاش کریں',
    'Directions': 'راستہ',
    'View in Google Maps': 'گوگل میپس میں دیکھیں',
    'Nearby offices': 'قریبی دفاتر',
    'Find nearby offices': 'قریبی دفاتر تلاش کریں',
    'Office feedback': 'دفتر کے بارے میں رائے',
    'Write Feedback': 'رائے لکھیں',
    'Submit Feedback': 'رائے جمع کریں',
    'Your feedback has been saved.': 'آپ کی رائے محفوظ ہوگئی ہے۔',
    'Application Tracking': 'درخواست کی پیروی',
    'Your applications': 'آپ کی درخواستیں',
    'Tracking ID': 'ٹریکنگ آئی ڈی',
    'Application details': 'درخواست کی تفصیلات',
    'Current status': 'موجودہ حیثیت',
    'Requirements, official links and nearby offices':
        'ضروریات، سرکاری روابط اور قریبی دفاتر',
    'Prepare application': 'درخواست تیار کریں',
    'Eligibility': 'اہلیت',
    'Documents': 'دستاویزات',
    'Document Vault': 'دستاویز والٹ',
    'Your document vault is empty': 'آپ کا دستاویز والٹ خالی ہے',
    'E-Identity': 'ای شناخت',
    'Personal details': 'ذاتی تفصیلات',
    'Add document': 'دستاویز شامل کریں',
    'Open document vault': 'دستاویز والٹ کھولیں',
    'Health Screen': 'صحت',
    'Find care, closer to you': 'اپنے قریب علاج تلاش کریں',
    'Hospital Care': 'ہسپتال کی سہولت',
    'Clinic': 'کلینک',
    'Medicine Finder': 'دوا تلاش کریں',
    'MEDICINE FINDER': 'دوا تلاش کریں',
    'Find My Best Medicine': 'میرے لیے بہترین دوا تلاش کریں',
    'Search Medicine': 'دوا تلاش کریں',
    'Scan Medicine Barcode': 'دوا کا بارکوڈ اسکین کریں',
    'Please enter a medicine name.': 'براہ کرم دوا کا نام درج کریں۔',
    'User Reviews': 'صارفین کے جائزے',
    'No medicines have been rated yet.': 'ابھی کسی دوا کی درجہ بندی نہیں ہوئی۔',
    'Education Screen': 'تعلیم',
    'Find Institutes Near You': 'اپنے قریب تعلیمی ادارے تلاش کریں',
    'Nearby Institutes Map': 'قریبی اداروں کا نقشہ',
    'Find My Best University': 'میرے لیے بہترین یونیورسٹی تلاش کریں',
    'Your University Matches': 'آپ کے لیے موزوں یونیورسٹیاں',
    'Institute': 'ادارہ',
    'Scholarship and funding options': 'اسکالرشپ اور مالی معاونت کے اختیارات',
    'Try another search or city.': 'دوسری تلاش یا شہر آزمائیں۔',
    'Unable to load institutes': 'ادارے لوڈ نہیں ہو سکے',
    'Islamic Services Screen': 'اسلامی خدمات',
    'Azan Times': 'اذان کے اوقات',
    "Today's Azan Times": 'آج کے اذان کے اوقات',
    'Azkar & Duas': 'اذکار اور دعائیں',
    'Qibla Direction': 'قبلہ کی سمت',
    'Jamaat Timings': 'جماعت کے اوقات',
    'Nearby Mosques': 'قریبی مساجد',
    'Mosque Details': 'مسجد کی تفصیلات',
    'Register Mosque': 'مسجد رجسٹر کریں',
    'Manage Jamaat Timings': 'جماعت کے اوقات منظم کریں',
    'Jamaat Timing History': 'جماعت کے اوقات کا تاریخچہ',
    'Tasbeeh': 'تسبیح',
    'Add Tasbeeh': 'تسبیح شامل کریں',
    'QIBLA': 'قبلہ',
    'Turn towards the Kaaba': 'خانہ کعبہ کی طرف رخ کریں',
    'Refresh location & compass': 'مقام اور قطب نما تازہ کریں',
    'Bills and money manager': 'بل اور مالیات کا انتظام',
    'Stay ahead of every bill': 'ہر بل کی بروقت ادائیگی کریں',
    'Add bill': 'بل شامل کریں',
    'Save bill': 'بل محفوظ کریں',
    'Bill reminders': 'بل کی یاد دہانیاں',
    'Due date': 'آخری تاریخ',
    'Payment locations': 'ادائیگی کے مقامات',
    'Monthly budget': 'ماہانہ بجٹ',
    'Set a budget': 'بجٹ مقرر کریں',
    'Income': 'آمدنی',
    'Expense': 'خرچ',
    'Savings goal': 'بچت کا ہدف',
    'News preferences': 'خبروں کی ترجیحات',
    'Categories': 'زمرے',
    'Recent Announcements': 'حالیہ اعلانات',
    'Read at source': 'اصل ماخذ پر پڑھیں',
    'Could not open the article.': 'مضمون نہیں کھولا جا سکا۔',
    'Appearance': 'ظاہری انداز',
    'App Permissions': 'ایپ کی اجازتیں',
    'Service updates': 'خدمات کی تازہ معلومات',
    'Biometric app lock': 'بایومیٹرک ایپ لاک',
    'Discoverable profile': 'قابل تلاش پروفائل',
    'Version 1.0.0': 'ورژن 1.0.0',
    'Could not open Google Maps directions.':
        'گوگل میپس میں راستہ نہیں کھولا جا سکا۔',
    'Google Maps could not be opened.': 'گوگل میپس نہیں کھل سکا۔',
    'Google Maps is unavailable on this device.':
        'اس ڈیوائس پر گوگل میپس دستیاب نہیں۔',
    'Website is not available.': 'ویب سائٹ دستیاب نہیں۔',
    'Phone number is not available.': 'فون نمبر دستیاب نہیں۔',
    'This service is not available right now.': 'یہ خدمت اس وقت دستیاب نہیں۔',
    'No service found': 'کوئی خدمت نہیں ملی',
    'Please type something to search.': 'تلاش کے لیے کچھ لکھیں۔',
    'Please type a service to search.': 'تلاش کے لیے خدمت کا نام لکھیں۔',
    'Choose language': 'زبان منتخب کریں',
    'Change language': 'زبان تبدیل کریں',
    'Administration': 'انتظامیہ',
    'More Services': 'مزید خدمات',
    'Pending announcements': 'زیرِ جائزہ اعلانات',
    'Pending review': 'زیرِ جائزہ',
    'No announcements are awaiting review.': 'کوئی اعلان جائزے کا منتظر نہیں۔',
    'Manage reports': 'رپورٹس کا انتظام',
    'All reports': 'تمام رپورٹس',
    'Refresh records': 'ریکارڈ دوبارہ لوڈ کریں',
    'This record is no longer available.': 'یہ ریکارڈ اب دستیاب نہیں۔',
    'The report will be removed from the queue and the reporter’s activity.':
        'رپورٹ فہرست اور رپورٹ کرنے والے کی سرگرمی سے ہٹا دی جائے گی۔',
    'Manage alerts': 'اطلاعات کا انتظام',
    'Mosque managers': 'مساجد کے منتظمین',
    'Remove mosque manager': 'مسجد کے منتظم کو ہٹائیں',
    'Mosque verification': 'مسجد کی تصدیق',
    'Delete complete history': 'مکمل تاریخچہ حذف کریں',
    'Delete history': 'تاریخچہ حذف کریں',
    'Choose from phone contacts': 'فون کے رابطوں سے منتخب کریں',
    'The phone contact picker is unavailable.': 'فون کے رابطے منتخب کرنے کی سہولت دستیاب نہیں۔',
    'Loading trusted contacts…': 'قابلِ اعتماد رابطے لوڈ ہو رہے ہیں…',
    'Location found': 'مقام مل گیا',
    'Allow location access': 'مقام تک رسائی کی اجازت دیں',
    'Weather unavailable': 'موسم کی معلومات دستیاب نہیں',
    'Checking SOS status…': 'ایس او ایس کی حالت چیک ہو رہی ہے…',
    'Could not verify SOS status.': 'ایس او ایس کی حالت کی تصدیق نہیں ہو سکی۔',
    'Add trusted contacts': 'قابلِ اعتماد رابطے شامل کریں',
    'Rename contact': 'رابطے کا نام بدلیں',
    'Admin sign-in': 'منتظم کا سائن اِن',
    'Citizen sign-in': 'شہری کا سائن اِن',
    'Use your administrator email and password.':
        'اپنا منتظم ای میل اور پاس ورڈ درج کریں۔',
    'This account does not have administrator access.':
        'اس اکاؤنٹ کو منتظم کی رسائی حاصل نہیں ہے۔',
    'Archive': 'محفوظات میں منتقل کریں',
    'Government AI Assistant': 'سرکاری خدمات کا اے آئی معاون',
    'Education AI Assistant': 'تعلیمی اے آئی معاون',
    'AI Health Assistant': 'اے آئی صحت معاون',
    'Alerts AI Assistant': 'اطلاعات اور حفاظت کا اے آئی معاون',
    'PakistanOne updates': 'پاکستان ون کی تازہ معلومات',
    'PakistanOne · One nation, one platform':
        'پاکستان ون · ایک قوم، ایک پلیٹ فارم',
    'Search services, bills, education...': 'خدمات، بل اور تعلیم تلاش کریں۔۔۔',
    'Search or scan medicines': 'ادویات تلاش یا اسکین کریں',
    'Medicine finder': 'دوا تلاش کریں',
    'Pin Mosque Location': 'مسجد کا مقام نقشے پر لگائیں',
    'No applications yet': 'ابھی کوئی درخواست نہیں',
    'No reviews yet.\nBe the first to review this medicine.':
        'ابھی کوئی جائزہ نہیں۔\nاس دوا کا پہلا جائزہ آپ دیں۔',
    'Government applications': 'سرکاری درخواستیں',
    'Academic matches needing funding':
        'تعلیمی لحاظ سے موزوں، مگر مالی معاونت درکار',
    'Add a CNIC or another document once, then reuse it with permission.':
        'شناختی کارڈ یا دوسری دستاویز ایک بار شامل کریں، پھر اجازت کے ساتھ دوبارہ استعمال کریں۔',
    'CNIC and citizen identity details':
        'شناختی کارڈ اور شہری شناخت کی تفصیلات',
    'Never share passwords or OTP codes':
        'پاس ورڈ یا او ٹی پی کوڈ کبھی کسی سے شیئر نہ کریں',
    'Email Address': 'ای میل ایڈریس',
    'Enter your email address': 'اپنا ای میل ایڈریس درج کریں',
    'Password': 'پاس ورڈ',
    'New Password': 'نیا پاس ورڈ',
    'Confirm Password': 'پاس ورڈ کی تصدیق کریں',
    'Confirm New Password': 'نئے پاس ورڈ کی تصدیق کریں',
    'Full Name': 'پورا نام',
    'Email is required': 'ای میل درج کرنا ضروری ہے',
    'Enter a valid email address': 'درست ای میل ایڈریس درج کریں',
    'Password is required': 'پاس ورڈ درج کرنا ضروری ہے',
    'Password must be at least 6 characters':
        'پاس ورڈ کم از کم 6 حروف کا ہونا چاہیے',
    'Please confirm your password': 'براہ کرم پاس ورڈ کی تصدیق کریں',
    'Passwords do not match': 'پاس ورڈ ایک جیسے نہیں ہیں',
    'Full Name is required': 'پورا نام درج کرنا ضروری ہے',
    'OTP is required': 'او ٹی پی درج کرنا ضروری ہے',
    'OTP must be exactly 6 digits': 'او ٹی پی ٹھیک 6 ہندسوں کا ہونا چاہیے',
    'OTP must be numeric': 'او ٹی پی صرف ہندسوں میں ہونا چاہیے',
    'Required': 'یہ خانہ پُر کرنا ضروری ہے',
    'Choose an option': 'ایک انتخاب کریں',
    'Enter a name.': 'نام درج کریں۔',
    'Enter a valid number': 'درست نمبر درج کریں',
    'Not available': 'دستیاب نہیں',
    'Unavailable': 'دستیاب نہیں',
    'Recently': 'حال ہی میں',
    'Please sign in again.': 'براہ کرم دوبارہ سائن اِن کریں۔',
    'Sign in again to continue.': 'جاری رکھنے کے لیے دوبارہ سائن اِن کریں۔',
    'Unable to load institute details.':
        'تعلیمی ادارے کی تفصیلات لوڈ نہیں ہو سکیں۔',
    'Failed to load weather data': 'موسم کی معلومات لوڈ نہیں ہو سکیں',
    'Location services are disabled.': 'مقام کی سہولت بند ہے۔',
    'Location permission denied.': 'مقام کی اجازت نہیں دی گئی۔',
    'Please turn on location.': 'براہ کرم مقام کی سہولت آن کریں۔',
    'The assistant is temporarily unavailable.':
        'معاون عارضی طور پر دستیاب نہیں ہے۔',
    'The assistant is temporarily unavailable. Please try again.':
        'معاون عارضی طور پر دستیاب نہیں ہے۔ براہ کرم دوبارہ کوشش کریں۔',
    'Assistant usage limit reached. Please try later.':
        'معاون کے استعمال کی حد پوری ہوگئی ہے۔ براہ کرم کچھ دیر بعد کوشش کریں۔',
    'Send': 'بھیجیں',
    'Refresh': 'تازہ کریں',
    'Clear search': 'تلاش صاف کریں',
    'My location': 'میرا مقام',
    'Show map': 'نقشہ دکھائیں',
    'Show list': 'فہرست دکھائیں',
    'I agree to the ': 'میں ',
    'Terms & Conditions': 'شرائط و ضوابط',
    ' and ': ' اور ',
    'Privacy Policy': 'رازداری کی پالیسی',
  };

  static final List<(RegExp, String Function(RegExpMatch))> _patterns = [
    (RegExp(r'^Call (.+)$'), (m) => '${m[1]} کو کال کریں'),
    (RegExp(r'^Explore (.+)$'), (m) => '${m[1]} دریافت کریں'),
    (RegExp(r'^Search: (.+)$'), (m) => 'تلاش: ${m[1]}'),
    (RegExp(r'^Within (.+) km$'), (m) => '${m[1]} کلومیٹر کے اندر'),
    (RegExp(r'^(.+) km away$'), (m) => '${m[1]} کلومیٹر دور'),
    (
      RegExp(r'^(.+) saved to your profile\.$'),
      (m) => '${m[1]} آپ کے پروفائل میں محفوظ ہوگیا۔',
    ),
    (RegExp(r'^Service: (.+)$'), (m) => 'خدمت: ${m[1]}'),
    (
      RegExp(r'^Confirm decision: (.+)$'),
      (m) => 'فیصلے کی تصدیق کریں: ${m[1]}',
    ),
    (RegExp(r'^Open evidence (.+)$'), (m) => 'ثبوت ${m[1]} کھولیں'),
    (RegExp(r'^Open (.+)$'), (m) => '${m[1]} کھولیں'),
    (RegExp(r'^(\d+) attachments?$'), (m) => '${m[1]} منسلک فائلیں'),
    (RegExp(r'^Helpful (\d+)$'), (m) => 'مددگار ${m[1]}'),
    (RegExp(r'^Comment (\d+)$'), (m) => 'تبصرے ${m[1]}'),
    (RegExp(r'^Closed (.+)$'), (m) => 'بند ہونے کی تاریخ: ${m[1]}'),
    (RegExp(r'^Your contact method: (.+)$'), (m) => 'آپ کا رابطہ: ${m[1]}'),
    (RegExp(r'^(.+) Map$'), (m) => '${m[1]} کا نقشہ'),
    (
      RegExp(r'^(.+) can be connected to the account API\.$'),
      (m) => '${m[1]} کو اکاؤنٹ اے پی آئی سے منسلک کیا جا سکتا ہے۔',
    ),
    (
      RegExp(r'^Medicine found for barcode (.+)$'),
      (m) => 'بارکوڈ ${m[1]} کے لیے دوا مل گئی',
    ),
    (RegExp(r'^Delete (.+)\?$'), (m) => '${m[1]} حذف کریں؟'),
    (RegExp(r'^Rate (.+)$'), (m) => '${m[1]} کی درجہ بندی کریں'),
    (RegExp(r'^(.+) out of 5$'), (m) => '5 میں سے ${m[1]}'),
    (RegExp(r'^Mosque role: (.+)$'), (m) => 'مسجد میں کردار: ${m[1]}'),
    (RegExp(r'^(.+) of (.+)$'), (m) => '${m[2]} میں سے ${m[1]}'),
  ];
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => AppLocalizations.supportedLocales.any(
    (supported) => supported.languageCode == locale.languageCode,
  );

  @override
  Future<AppLocalizations> load(Locale locale) =>
      SynchronousFuture(AppLocalizations(locale));

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

extension LocalizedString on String {
  String tr(BuildContext context) =>
      AppLocalizations.of(context).translate(this);

  String get trCurrent => AppLocaleState.translate(this);
}

/// Locale access for validation and formatting code that has no BuildContext.
class AppLocaleState {
  AppLocaleState._();

  static Locale _locale = const Locale('en');

  static String get languageCode => _locale.languageCode;

  static void setLocale(Locale locale) {
    _locale = Locale(locale.languageCode == 'ur' ? 'ur' : 'en');
  }

  static String translate(String source) =>
      AppLocalizations(_locale).translate(source);
}
