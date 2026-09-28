from contextlib import asynccontextmanager
from pathlib import Path

import joblib
from fastapi import FastAPI
from pydantic import BaseModel, Field, field_validator


MODEL_DIR = Path(__file__).resolve().parent / "model"


class ClassifyRequest(BaseModel):
    text: str = Field(min_length=1, max_length=500)

    @field_validator("text")
    @classmethod
    def reject_blank_text(cls, value: str) -> str:
        value = value.strip()
        if not value:
            raise ValueError("text must not be blank")
        return value


class ClassifyResponse(BaseModel):
    serviceId: str
    confidence: float = Field(ge=0.0, le=1.0)


@asynccontextmanager
async def lifespan(app: FastAPI):
    classifier_path = MODEL_DIR / "classifier.joblib"
    vectorizer_path = MODEL_DIR / "vectorizer.joblib"
    if not classifier_path.exists() or not vectorizer_path.exists():
        raise RuntimeError("Model artifacts are missing. Run: python train.py")
    app.state.classifier = joblib.load(classifier_path)
    app.state.vectorizer = joblib.load(vectorizer_path)
    yield


app = FastAPI(
    title="PakistanOne AI Classifier",
    lifespan=lifespan,
    docs_url=None,
    redoc_url=None,
    openapi_url=None,
)


@app.post("/classify", response_model=ClassifyResponse)
def classify(request: ClassifyRequest) -> ClassifyResponse:
    features = app.state.vectorizer.transform([request.text])
    probabilities = app.state.classifier.predict_proba(features)[0]
    best_index = int(probabilities.argmax())
    return ClassifyResponse(
        serviceId=str(app.state.classifier.classes_[best_index]),
        confidence=float(probabilities[best_index]),
    )
