from pathlib import Path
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


def load_dataset() -> pd.DataFrame:
    data = pd.read_csv(DATA_PATH, encoding="utf-8")
    if list(data.columns) != ["text", "serviceId", "groupId"]:
        raise ValueError("intents.csv must contain exactly: text,serviceId,groupId")

    data = data.dropna().copy()
    data["text"] = data["text"].astype(str).str.strip()
    data["serviceId"] = data["serviceId"].astype(str).str.strip()
    data["groupId"] = data["groupId"].astype(str).str.strip()
    data = data[(data["text"] != "") & (data["serviceId"] != "") & (data["groupId"] != "")].drop_duplicates()

    counts = data["serviceId"].value_counts()
    if len(counts) < 2 or counts.min() < 4:
        raise ValueError("Each serviceId needs at least four distinct examples.")
    return data


def train() -> None:
    data = load_dataset()
    splitter = StratifiedGroupKFold(n_splits=5, shuffle=True, random_state=42)
    train_indices, test_indices = next(splitter.split(
        data["text"], data["serviceId"], groups=data["groupId"]
    ))
    train_text = data.iloc[train_indices]["text"]
    train_labels = data.iloc[train_indices]["serviceId"]
    test_text = data.iloc[test_indices]["text"]
    test_labels = data.iloc[test_indices]["serviceId"]

    # Character n-grams handle spelling variation in Roman Urdu and preserve
    # useful word fragments across English, Urdu, and Roman Urdu input.
    vectorizer = TfidfVectorizer(
        analyzer="char_wb",
        ngram_range=(4, 6),
        lowercase=True,
        sublinear_tf=True,
    )
    train_features = vectorizer.fit_transform(train_text)
    test_features = vectorizer.transform(test_text)

    classifier = LogisticRegression(
        max_iter=1000,
        class_weight="balanced",
        C=20.0,
        random_state=42,
    )
    classifier.fit(train_features, train_labels)

    predictions = classifier.predict(test_features)
    accuracy = accuracy_score(test_labels, predictions)
    report = classification_report(test_labels, predictions, zero_division=0, output_dict=True)
    labels = sorted(data["serviceId"].unique())
    matrix = confusion_matrix(test_labels, predictions, labels=labels)
    print(f"Held-out accuracy: {accuracy:.3f}")
    print(classification_report(test_labels, predictions, zero_division=0))

    # The split above is only for evaluation. Refit the deployable artifacts on
    # every reviewed example so the small starter dataset is used in full.
    all_features = vectorizer.fit_transform(data["text"])
    classifier.fit(all_features, data["serviceId"])

    MODEL_DIR.mkdir(parents=True, exist_ok=True)
    joblib.dump(classifier, MODEL_DIR / "classifier.joblib")
    joblib.dump(vectorizer, MODEL_DIR / "vectorizer.joblib")
    (MODEL_DIR / "metrics.json").write_text(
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
    pd.DataFrame(matrix, index=labels, columns=labels).to_csv(
        MODEL_DIR / "confusion_matrix.csv", encoding="utf-8-sig"
    )
    print(f"Saved model artifacts to {MODEL_DIR}")


if __name__ == "__main__":
    train()
