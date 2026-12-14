import csv
from pathlib import Path


OUTPUT_PATH = Path(__file__).resolve().parent / "data" / "intents.csv"

# The service vocabulary below supplies distinct document/service concepts.
# Natural question styles later turn them into 50 phrases per language, giving
# every class 150 balanced examples across English, Roman Urdu and Urdu.
INTENTS = {
    "out-of-domain": {
        "en": (["tell me", "show me", "help me with", "give me information about", "I want to know"], ["today's weather", "the latest cricket score", "a cooking recipe", "movie recommendations", "online shopping deals", "medical treatment", "my bank balance", "a train schedule", "private job vacancies", "a music playlist"], ["please"]),
        "roman": (["batao", "dikhao", "madad karo", "maloomat do", "main janna chahta hoon"], ["aaj ka mausam", "latest cricket score", "khana banane ki recipe", "film recommendations", "online shopping deals", "medical treatment", "bank balance", "train ka schedule", "private jobs", "music playlist"], ["please"]),
        "ur": (["بتائیں", "دکھائیں", "مدد کریں", "معلومات دیں", "میں جاننا چاہتا ہوں"], ["آج کا موسم", "تازہ کرکٹ اسکور", "کھانا پکانے کی ترکیب", "فلموں کی تجاویز", "آن لائن خریداری کی رعایت", "طبی علاج", "بینک بیلنس", "ٹرین کا شیڈول", "نجی ملازمتیں", "موسیقی کی فہرست"], ["براہ کرم"]),
    },
    "cnic-renewal": {
        "en": (["renew", "update", "revalidate", "apply to renew", "get a renewed copy of"], ["my expired CNIC", "an expired identity card", "my old smart card", "a CNIC with ended validity", "my NADRA identity card"], ["online", "through NADRA"]),
        "roman": (["renew karwana hai", "update karna hai", "dobara valid karwana hai", "renewal apply karni hai", "naya karwana hai"], ["mera expired CNIC", "purana shanakhti card", "muddat khatam CNIC", "NADRA identity card", "expire hua smart card"], ["online", "NADRA se"]),
        "ur": (["کی تجدید کرنی ہے", "اپ ڈیٹ کروانا ہے", "دوبارہ کارآمد کروانا ہے", "کی تجدید کے لیے درخواست دینی ہے", "نیا کروانا ہے"], ["میرا زائد المیعاد شناختی کارڈ", "پرانا شناختی کارڈ", "مدت ختم شدہ شناختی کارڈ", "نادرا شناختی کارڈ", "ختم شدہ اسمارٹ کارڈ"], ["آن لائن", "نادرا سے"]),
    },
    "cnic-replacement": {
        "en": (["replace", "get a duplicate of", "apply again for", "request a replacement for", "recover"], ["my lost CNIC", "my stolen identity card", "a damaged smart card", "my missing CNIC", "a broken NADRA card"], ["online", "through NADRA"]),
        "roman": (["replace karwana hai", "duplicate banwana hai", "dobara hasil karna hai", "replacement apply karni hai", "wapas banwana hai"], ["gum hua CNIC", "chori hua shanakhti card", "kharab smart card", "mera CNIC kho gaya", "toota NADRA card"], ["online", "NADRA se"]),
        "ur": (["بدلوانا ہے", "کی نقل بنوانی ہے", "دوبارہ حاصل کرنا ہے", "کے متبادل کی درخواست دینی ہے", "دوبارہ بنوانا ہے"], ["گم شدہ شناختی کارڈ", "چوری شدہ شناختی کارڈ", "خراب اسمارٹ کارڈ", "لاپتہ شناختی کارڈ", "ٹوٹا ہوا نادرا کارڈ"], ["آن لائن", "نادرا سے"]),
    },
    "frc": {
        "en": (["get", "apply for", "download", "request", "obtain"], ["a family registration certificate", "my NADRA family record", "an FRC", "a certificate of family members", "my family tree certificate"], ["online", "from NADRA"]),
        "roman": (["hasil karna hai", "apply karna hai", "download karna hai", "banwana hai", "nikalwana hai"], ["family registration certificate", "NADRA family record", "FRC", "khandan ke afrad ka certificate", "family tree certificate"], ["online", "NADRA se"]),
        "ur": (["حاصل کرنا ہے", "کے لیے درخواست دینی ہے", "ڈاؤن لوڈ کرنا ہے", "بنوانا ہے", "نکلوانا ہے"], ["فیملی رجسٹریشن سرٹیفکیٹ", "نادرا خاندانی ریکارڈ", "ایف آر سی", "خاندان کے افراد کا سرٹیفکیٹ", "خاندانی شجرے کا سرٹیفکیٹ"], ["آن لائن", "نادرا سے"]),
    },
    "nicop": {
        "en": (["apply for", "renew", "get", "request", "check the process for"], ["a NICOP", "an overseas Pakistani identity card", "my overseas smart card", "a NADRA card for living abroad", "a national card for an overseas citizen"], ["online", "through NADRA"]),
        "roman": (["apply karna hai", "renew karwana hai", "hasil karna hai", "banwana hai", "process maloom karna hai"], ["NICOP", "overseas Pakistani identity card", "bahar mulk wala smart card", "overseas NADRA card", "samandar paar Pakistani card"], ["online", "NADRA se"]),
        "ur": (["کے لیے درخواست دینی ہے", "کی تجدید کرنی ہے", "حاصل کرنا ہے", "بنوانا ہے", "کا طریقہ معلوم کرنا ہے"], ["نائیکوپ", "بیرون ملک پاکستانی شناختی کارڈ", "اوورسیز اسمارٹ کارڈ", "بیرون ملک نادرا کارڈ", "سمندر پار پاکستانی کارڈ"], ["آن لائن", "نادرا سے"]),
    },
    "passport-renewal": {
        "en": (["renew", "extend", "apply to renew", "replace after expiry", "check renewal for"], ["my expired passport", "a Pakistani passport", "my old passport", "a passport nearing expiry", "my machine readable passport"], ["online", "through DGIP"]),
        "roman": (["renew karwana hai", "muddat barhani hai", "renewal apply karni hai", "expiry ke baad badalna hai", "renewal check karni hai"], ["expired passport", "Pakistani passport", "purana passport", "expire hone wala passport", "machine readable passport"], ["online", "DGIP se"]),
        "ur": (["کی تجدید کرنی ہے", "کی مدت بڑھانی ہے", "کی تجدید کے لیے درخواست دینی ہے", "میعاد ختم ہونے پر بدلنا ہے", "کی تجدید معلوم کرنی ہے"], ["زائد المیعاد پاسپورٹ", "پاکستانی پاسپورٹ", "پرانا پاسپورٹ", "میعاد ختم ہونے والا پاسپورٹ", "مشین ریڈایبل پاسپورٹ"], ["آن لائن", "ڈی جی آئی پی سے"]),
    },
    "driving-license": {
        "en": (["apply for", "renew", "get", "request", "check requirements for"], ["a permanent driving licence", "my full driving licence", "a motorcar licence", "a motorcycle driving licence", "my expired driving licence"], ["in Khyber Pakhtunkhwa", "through KP traffic police"]),
        "roman": (["apply karna hai", "renew karwana hai", "hasil karna hai", "banwana hai", "requirements dekhni hain"], ["permanent driving licence", "full driving licence", "car licence", "motorcycle licence", "expired driving licence"], ["Khyber Pakhtunkhwa mein", "KP traffic police se"]),
        "ur": (["کے لیے درخواست دینی ہے", "کی تجدید کرنی ہے", "حاصل کرنا ہے", "بنوانا ہے", "کی شرائط دیکھنی ہیں"], ["مستقل ڈرائیونگ لائسنس", "مکمل ڈرائیونگ لائسنس", "کار لائسنس", "موٹر سائیکل لائسنس", "زائد المیعاد ڈرائیونگ لائسنس"], ["خیبر پختونخوا میں", "کے پی ٹریفک پولیس سے"]),
    },
    "learner-driving-license": {
        "en": (["apply for", "get", "request", "learn the process for", "check documents for"], ["a learner driving permit", "my first learner licence", "a learning permit for a car", "a motorcycle learner permit", "a temporary learner licence"], ["in Khyber Pakhtunkhwa", "through KP traffic police"]),
        "roman": (["apply karna hai", "hasil karna hai", "banwana hai", "process maloom karna hai", "documents dekhne hain"], ["learner driving permit", "pehla learner licence", "car learning permit", "motorcycle learner permit", "temporary learner licence"], ["Khyber Pakhtunkhwa mein", "KP traffic police se"]),
        "ur": (["کے لیے درخواست دینی ہے", "حاصل کرنا ہے", "بنوانا ہے", "کا طریقہ معلوم کرنا ہے", "کے کاغذات دیکھنے ہیں"], ["لرنر ڈرائیونگ پرمٹ", "پہلا لرنر لائسنس", "کار سیکھنے کا پرمٹ", "موٹر سائیکل لرنر پرمٹ", "عارضی لرنر لائسنس"], ["خیبر پختونخوا میں", "کے پی ٹریفک پولیس سے"]),
    },
    "tax-filer-status": {
        "en": (["check", "verify", "find", "confirm", "look up"], ["my tax filer status", "my name on the active taxpayer list", "my FBR ATL status", "whether I am a filer", "my income tax registration status"], ["online", "on the FBR portal"]),
        "roman": (["check karna hai", "verify karna hai", "maloom karna hai", "confirm karna hai", "dekhna hai"], ["tax filer status", "active taxpayer list mein naam", "FBR ATL status", "main filer hoon ya nahi", "income tax registration status"], ["online", "FBR portal par"]),
        "ur": (["چیک کرنا ہے", "تصدیق کرنی ہے", "معلوم کرنا ہے", "یقینی بنانا ہے", "دیکھنا ہے"], ["ٹیکس فائلر اسٹیٹس", "ایکٹو ٹیکس پیئر لسٹ میں نام", "ایف بی آر اے ٹی ایل اسٹیٹس", "میں فائلر ہوں یا نہیں", "انکم ٹیکس رجسٹریشن اسٹیٹس"], ["آن لائن", "ایف بی آر پورٹل پر"]),
    },
    "police-character-certificate": {
        "en": (["apply for", "get", "request", "obtain", "check requirements for"], ["a police character certificate", "a police clearance certificate", "a good conduct certificate", "my criminal record clearance", "a character verification certificate"], ["in Khyber Pakhtunkhwa", "from KP Police"]),
        "roman": (["apply karna hai", "hasil karna hai", "banwana hai", "nikalwana hai", "requirements dekhni hain"], ["police character certificate", "police clearance certificate", "good conduct certificate", "criminal record clearance", "character verification certificate"], ["Khyber Pakhtunkhwa mein", "KP Police se"]),
        "ur": (["کے لیے درخواست دینی ہے", "حاصل کرنا ہے", "بنوانا ہے", "نکلوانا ہے", "کی شرائط دیکھنی ہیں"], ["پولیس کریکٹر سرٹیفکیٹ", "پولیس کلیئرنس سرٹیفکیٹ", "حسن کردار سرٹیفکیٹ", "مجرمانہ ریکارڈ کلیئرنس", "کردار کی تصدیق کا سرٹیفکیٹ"], ["خیبر پختونخوا میں", "کے پی پولیس سے"]),
    },
    "birth-certificate": {
        "en": (["apply for", "get", "register for", "request", "obtain"], ["a birth certificate", "my child's birth certificate", "a computerized birth record", "a union council birth certificate", "a late birth registration certificate"], ["in Khyber Pakhtunkhwa", "from the local council"]),
        "roman": (["apply karna hai", "hasil karna hai", "registration karni hai", "banwana hai", "nikalwana hai"], ["birth certificate", "bachay ka birth certificate", "computerized paidaish record", "union council birth certificate", "late birth registration certificate"], ["Khyber Pakhtunkhwa mein", "local council se"]),
        "ur": (["کے لیے درخواست دینی ہے", "حاصل کرنا ہے", "اندراج کروانا ہے", "بنوانا ہے", "نکلوانا ہے"], ["پیدائش کا سرٹیفکیٹ", "بچے کا پیدائشی سرٹیفکیٹ", "کمپیوٹرائزڈ پیدائش ریکارڈ", "یونین کونسل پیدائشی سرٹیفکیٹ", "تاخیر سے پیدائش اندراج کا سرٹیفکیٹ"], ["خیبر پختونخوا میں", "مقامی کونسل سے"]),
    },
    "domicile-certificate": {
        "en": (["apply for", "get", "request", "obtain", "check requirements for"], ["a domicile certificate", "my KP domicile", "a district residence certificate", "an Abbottabad domicile", "a permanent residence certificate"], ["in Khyber Pakhtunkhwa", "from the district administration"]),
        "roman": (["apply karna hai", "hasil karna hai", "banwana hai", "nikalwana hai", "requirements dekhni hain"], ["domicile certificate", "KP domicile", "district residence certificate", "Abbottabad domicile", "permanent residence certificate"], ["Khyber Pakhtunkhwa mein", "district administration se"]),
        "ur": (["کے لیے درخواست دینی ہے", "حاصل کرنا ہے", "بنوانا ہے", "نکلوانا ہے", "کی شرائط دیکھنی ہیں"], ["ڈومیسائل سرٹیفکیٹ", "خیبر پختونخوا ڈومیسائل", "ضلعی رہائش سرٹیفکیٹ", "ایبٹ آباد ڈومیسائل", "مستقل رہائش سرٹیفکیٹ"], ["خیبر پختونخوا میں", "ضلعی انتظامیہ سے"]),
    },
    "degree-attestation": {
        "en": (["attest", "verify", "apply to attest", "get verification for", "check attestation of"], ["my university degree", "an HEC degree", "my academic qualification", "a bachelor's degree", "my higher education documents"], ["online", "through HEC"]),
        "roman": (["attest karwani hai", "verify karwani hai", "attestation apply karni hai", "verification leni hai", "tasdeeq check karni hai"], ["university degree", "HEC degree", "academic qualification", "bachelor degree", "higher education documents"], ["online", "HEC se"]),
        "ur": (["کی تصدیق کروانی ہے", "ویری فائی کروانی ہے", "کی تصدیق کے لیے درخواست دینی ہے", "کی توثیق لینی ہے", "کی تصدیق چیک کرنی ہے"], ["یونیورسٹی ڈگری", "ایچ ای سی ڈگری", "تعلیمی قابلیت", "بیچلر ڈگری", "اعلیٰ تعلیمی دستاویزات"], ["آن لائن", "ایچ ای سی سے"]),
    },
}


TEMPLATES = {
    "en": [
        "I need {item}",
        "How can I get {item}?",
        "What documents are required for {item}?",
        "How much is the fee for {item}?",
        "How long does {item} take?",
        "Where should I apply for {item}?",
        "Can I apply online for {item}?",
        "Who is eligible for {item}?",
        "I urgently need help with {item}",
        "Please explain the complete process for {item}",
    ],
    "roman": [
        "mujhe {item} chahiye",
        "{item} kaise milega?",
        "{item} ke liye kon se documents chahiye?",
        "{item} ki fee kitni hai?",
        "{item} banne mein kitna time lagta hai?",
        "{item} ke liye kahan apply karun?",
        "kya {item} online apply ho sakta hai?",
        "{item} ke liye kon eligible hai?",
        "mujhe foran {item} mein madad chahiye",
        "{item} ka poora process samjha dein",
    ],
    "ur": [
        "مجھے {item} چاہیے",
        "{item} کیسے حاصل ہوگا؟",
        "{item} کے لیے کون سے کاغذات درکار ہیں؟",
        "{item} کی فیس کتنی ہے؟",
        "{item} بننے میں کتنا وقت لگتا ہے؟",
        "{item} کے لیے کہاں درخواست دوں؟",
        "کیا {item} کے لیے آن لائن درخواست دی جا سکتی ہے؟",
        "{item} کے لیے کون اہل ہے؟",
        "مجھے فوری طور پر {item} میں مدد چاہیے",
        "{item} کا مکمل طریقہ سمجھا دیں",
    ],
}


class LegacyIntentDatasetGenerator:
    def __init__(
        self,
        intents=INTENTS,
        templates=TEMPLATES,
        output_path=OUTPUT_PATH,
        csv_library=csv,
    ):
        self.intents = intents
        self.templates = templates
        self.output_path = output_path
        self.csv = csv_library
        self.languages = ("en", "roman", "ur")
        self.expected_rows = 1950

    def generate_rows(self):
        rows = []
        for service_id, languages in self.intents.items():
            for language in self.languages:
                _actions, objects, _contexts = languages[language]
                templates = self.templates[language]
                # Service classes use five distinct concepts x ten question styles.
                # The rejection class has ten topics x five styles. groupId keeps all
                # rewrites of the same concept together during evaluation.
                selected_templates = templates if len(objects) == 5 else templates[:5]
                for object_index, object_name in enumerate(objects):
                    group_id = f"{service_id}:{language}:{object_index}"
                    for template in selected_templates:
                        text = template.format(item=object_name)
                        rows.append((" ".join(text.split()), service_id, group_id))
        labelled = {(text, service_id) for text, service_id, _group_id in rows}
        if len(rows) != self.expected_rows or len(labelled) != self.expected_rows:
            raise RuntimeError("Expected exactly 1,950 unique labelled examples.")
        return rows

    def write_rows(self, rows):
        self.output_path.parent.mkdir(parents=True, exist_ok=True)
        with self.output_path.open(
            "w", encoding="utf-8-sig", newline=""
        ) as handle:
            writer = self.csv.writer(handle)
            writer.writerow(["text", "serviceId", "groupId"])
            writer.writerows(rows)

    def run(self):
        rows = self.generate_rows()
        self.write_rows(rows)
        print(f"Wrote {len(rows)} examples to {self.output_path}")
        print(
            "Each of 13 classes has 150 examples: "
            "50 English, 50 Roman Urdu, 50 Urdu."
        )


legacy_intent_dataset_generator = LegacyIntentDatasetGenerator()


def generate_rows():
    return legacy_intent_dataset_generator.generate_rows()


def main():
    legacy_intent_dataset_generator.run()


if __name__ == "__main__":
    # Backward-compatible entry point: always build the reviewed natural set.
    from generate_natural_intents import (
        natural_intent_dataset_generator,
    )
    natural_intent_dataset_generator.run()
