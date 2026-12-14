import csv
from pathlib import Path
from typing import Any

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


class NaturalIntentDatasetGenerator:
    def __init__(
        self,
        utterances: dict[str, Any] = BASE_UTTERANCES,
        frames: dict[str, list[str]] = FRAMES,
        output_path: Path = OUTPUT_PATH,
        csv_library: Any = csv,
    ):
        self.utterances = utterances
        self.frames = frames
        self.output_path = output_path
        self.csv = csv_library
        self.languages = ("en", "roman", "ur")
        self.expected_rows = 1950

    def generate_rows(self) -> list[tuple[str, str, str]]:
        rows = []
        for service_id, languages in self.utterances.items():
            for language in self.languages:
                utterances = languages[language]
                if len(utterances) != 5:
                    raise RuntimeError(
                        f"{service_id}/{language} must have five core utterances"
                    )
                for index, utterance in enumerate(utterances):
                    group_id = f"{service_id}:{language}:{index}"
                    for frame in self.frames[language]:
                        rows.append((
                            frame.format(text=utterance),
                            service_id,
                            group_id,
                        ))
        labelled = {(text, service_id) for text, service_id, _group_id in rows}
        if len(rows) != self.expected_rows or len(labelled) != self.expected_rows:
            raise RuntimeError("Expected exactly 1,950 unique labelled examples")
        return rows

    def write_rows(self, rows: list[tuple[str, str, str]]) -> None:
        with self.output_path.open("w", encoding="utf-8-sig", newline="") as handle:
            writer = self.csv.writer(handle)
            writer.writerow(["text", "serviceId", "groupId"])
            writer.writerows(rows)

    def run(self) -> None:
        rows = self.generate_rows()
        self.write_rows(rows)
        print(f"Wrote {len(rows)} natural examples to {self.output_path}")


natural_intent_dataset_generator = NaturalIntentDatasetGenerator()


def generate_rows() -> list[tuple[str, str, str]]:
    return natural_intent_dataset_generator.generate_rows()


def main() -> None:
    natural_intent_dataset_generator.run()


if __name__ == "__main__":
    natural_intent_dataset_generator.run()
