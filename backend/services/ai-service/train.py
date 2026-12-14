from pathlib import Path
from typing import Any
import json

import joblib
import pandas as pd
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import accuracy_score, classification_report, confusion_matrix
from sklearn.model_selection import StratifiedGroupKFold


BASE_DIR = Path(__file__).resolve().parent
DATA_PATH = BASE_DIR / "data" / "intents.csv"
MODEL_DIR = BASE_DIR / "model"


class IntentClassifierTrainer:
    def __init__(
        self,
        data_path: Path = DATA_PATH,
        model_directory: Path = MODEL_DIR,
        pandas_library: Any = pd,
        joblib_library: Any = joblib,
    ):
        self.data_path = data_path
        self.model_directory = model_directory
        self.pandas = pandas_library
        self.joblib = joblib_library
        self.random_state = 42
        self.split_count = 5

    def load_dataset(self) -> pd.DataFrame:
        data = self.pandas.read_csv(self.data_path, encoding="utf-8")
        if list(data.columns) != ["text", "serviceId", "groupId"]:
            raise ValueError("intents.csv must contain exactly: text,serviceId,groupId")

        data = data.dropna().copy()
        data["text"] = data["text"].astype(str).str.strip()
        data["serviceId"] = data["serviceId"].astype(str).str.strip()
        data["groupId"] = data["groupId"].astype(str).str.strip()
        data = data[
            (data["text"] != "") &
            (data["serviceId"] != "") &
            (data["groupId"] != "")
        ].drop_duplicates()

        counts = data["serviceId"].value_counts()
        if len(counts) < 2 or counts.min() < 4:
            raise ValueError("Each serviceId needs at least four distinct examples.")
        return data

    def create_splitter(self) -> StratifiedGroupKFold:
        return StratifiedGroupKFold(
            n_splits=self.split_count,
            shuffle=True,
            random_state=self.random_state,
        )

    def create_vectorizer(self) -> TfidfVectorizer:
        return TfidfVectorizer(
            analyzer="char_wb",
            ngram_range=(4, 6),
            lowercase=True,
            sublinear_tf=True,
        )

    def create_classifier(self) -> LogisticRegression:
        return LogisticRegression(
            max_iter=1000,
            class_weight="balanced",
            C=20.0,
            random_state=self.random_state,
        )

    def save_artifacts(
        self,
        data: pd.DataFrame,
        labels: list[str],
        test_labels: pd.Series,
        accuracy: float,
        report: dict[str, Any],
        matrix: Any,
        classifier: LogisticRegression,
        vectorizer: TfidfVectorizer,
    ) -> None:
        self.model_directory.mkdir(parents=True, exist_ok=True)
        self.joblib.dump(classifier, self.model_directory / "classifier.joblib")
        self.joblib.dump(vectorizer, self.model_directory / "vectorizer.joblib")
        (self.model_directory / "metrics.json").write_text(
            json.dumps({
                "datasetRows": len(data),
                "classCount": len(labels),
                "heldOutRows": len(test_labels),
                "accuracy": accuracy,
                "evaluation": "5-fold stratified group split; one fold reported, related rewrites kept together",
                "classificationReport": report,
            }, ensure_ascii=False, indent=2),
            encoding="utf-8",
        )
        self.pandas.DataFrame(matrix, index=labels, columns=labels).to_csv(
            self.model_directory / "confusion_matrix.csv",
            encoding="utf-8-sig",
        )

    def train(self) -> None:
        data = self.load_dataset()
        splitter = self.create_splitter()
        train_indices, test_indices = next(splitter.split(
            data["text"], data["serviceId"], groups=data["groupId"]
        ))
        train_text = data.iloc[train_indices]["text"]
        train_labels = data.iloc[train_indices]["serviceId"]
        test_text = data.iloc[test_indices]["text"]
        test_labels = data.iloc[test_indices]["serviceId"]

        vectorizer = self.create_vectorizer()
        train_features = vectorizer.fit_transform(train_text)
        test_features = vectorizer.transform(test_text)

        classifier = self.create_classifier()
        classifier.fit(train_features, train_labels)

        predictions = classifier.predict(test_features)
        accuracy = accuracy_score(test_labels, predictions)
        report = classification_report(
            test_labels, predictions, zero_division=0, output_dict=True
        )
        labels = sorted(data["serviceId"].unique())
        matrix = confusion_matrix(test_labels, predictions, labels=labels)
        print(f"Held-out accuracy: {accuracy:.3f}")
        print(classification_report(test_labels, predictions, zero_division=0))

        all_features = vectorizer.fit_transform(data["text"])
        classifier.fit(all_features, data["serviceId"])
        self.save_artifacts(
            data, labels, test_labels, accuracy, report, matrix, classifier, vectorizer
        )
        print(f"Saved model artifacts to {self.model_directory}")

    def run(self) -> None:
        self.train()


intent_classifier_trainer = IntentClassifierTrainer()


def load_dataset() -> pd.DataFrame:
    return intent_classifier_trainer.load_dataset()


def train() -> None:
    intent_classifier_trainer.train()


if __name__ == "__main__":
    intent_classifier_trainer.run()
