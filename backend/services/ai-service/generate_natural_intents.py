import csv
from pathlib import Path

from intent_phrases import BASE_UTTERANCES


OUTPUT_PATH = Path(__file__).resolve().parent / "data" / "intents.csv"

FRAMES = {
    "en": [
        "{text}", "Please help me with this: {text}",
        "I need guidance about this: {text}", "Could you explain this for me: {text}",
        "I am looking for reliable information about this: {text}",
        "Can you guide me? {text}", "This is what I need help with: {text}",
        "Please tell me what to do: {text}", "I have a question: {text}",
        "Could you provide the correct steps? {text}",
    ],
    "roman": [
        "{text}", "please meri madad karein: {text}",
        "mujhe is bare mein guide karein: {text}", "ye baat samjha dein: {text}",
        "sahi maloomat chahiye: {text}", "kya aap guide kar sakte hain? {text}",
        "mujhe is ka jawab chahiye: {text}", "please bata dein kya karun: {text}",
        "mera sawal hai: {text}", "sahi steps bata dein: {text}",
    ],
    "ur": [
        "{text}", "براہ کرم میری مدد کریں: {text}",
        "اس بارے میں رہنمائی چاہیے: {text}", "یہ بات سمجھا دیں: {text}",
        "درست معلومات درکار ہیں: {text}", "کیا آپ رہنمائی کر سکتے ہیں؟ {text}",
        "مجھے اس کا جواب چاہیے: {text}", "براہ کرم بتائیں کیا کروں: {text}",
        "میرا سوال ہے: {text}", "صحیح مراحل بتائیں: {text}",
    ],
}


def generate_rows():
    rows = []
    for service_id, languages in BASE_UTTERANCES.items():
        for language in ("en", "roman", "ur"):
            utterances = languages[language]
            if len(utterances) != 5:
                raise RuntimeError(f"{service_id}/{language} must have five core utterances")
            for index, utterance in enumerate(utterances):
                group_id = f"{service_id}:{language}:{index}"
                for frame in FRAMES[language]:
                    rows.append((frame.format(text=utterance), service_id, group_id))
    labelled = {(text, service_id) for text, service_id, _group_id in rows}
    if len(rows) != 1950 or len(labelled) != 1950:
        raise RuntimeError("Expected exactly 1,950 unique labelled examples")
    return rows


def main():
    rows = generate_rows()
    with OUTPUT_PATH.open("w", encoding="utf-8-sig", newline="") as handle:
        writer = csv.writer(handle)
        writer.writerow(["text", "serviceId", "groupId"])
        writer.writerows(rows)
    print(f"Wrote {len(rows)} natural examples to {OUTPUT_PATH}")


if __name__ == "__main__":
    main()
