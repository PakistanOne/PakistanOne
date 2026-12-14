from contextlib import asynccontextmanager
from pathlib import Path
from typing import Any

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


class ModelArtifactLoader:
    def __init__(self, model_directory: Path = MODEL_DIR, joblib_library: Any = joblib):
        self.model_directory = model_directory
        self.joblib = joblib_library
        self.classifier_path = self.model_directory / "classifier.joblib"
        self.vectorizer_path = self.model_directory / "vectorizer.joblib"

    def validate_artifacts(self) -> None:
        if not self.classifier_path.exists() or not self.vectorizer_path.exists():
            raise RuntimeError("Model artifacts are missing. Run: python train.py")

    def load_into(self, application: FastAPI) -> None:
        self.validate_artifacts()
        application.state.classifier = self.joblib.load(self.classifier_path)
        application.state.vectorizer = self.joblib.load(self.vectorizer_path)


class IntentClassifierService:
    def classify(self, text: str, classifier: Any, vectorizer: Any) -> ClassifyResponse:
        features = vectorizer.transform([text])
        probabilities = classifier.predict_proba(features)[0]
        best_index = int(probabilities.argmax())
        return ClassifyResponse(
            serviceId=str(classifier.classes_[best_index]),
            confidence=float(probabilities[best_index]),
        )


class AIServiceApplication:
    def __init__(
        self,
        artifact_loader: ModelArtifactLoader | None = None,
        classifier_service: IntentClassifierService | None = None,
        fastapi_class: type[FastAPI] = FastAPI,
    ):
        self.artifact_loader = artifact_loader or ModelArtifactLoader()
        self.classifier_service = classifier_service or IntentClassifierService()
        self.fastapi_class = fastapi_class
        self.app = self.create_app()

    @asynccontextmanager
    async def lifespan(self, application: FastAPI):
        self.artifact_loader.load_into(application)
        yield

    def create_app(self) -> FastAPI:
        application = self.fastapi_class(
            title="PakistanOne AI Classifier",
            lifespan=self.lifespan,
            docs_url=None,
            redoc_url=None,
            openapi_url=None,
        )
        application.add_api_route(
            "/classify",
            self.classify,
            methods=["POST"],
            response_model=ClassifyResponse,
        )
        return application

    def classify(self, request: ClassifyRequest) -> ClassifyResponse:
        return self.classifier_service.classify(
            request.text,
            self.app.state.classifier,
            self.app.state.vectorizer,
        )


ai_service_application = AIServiceApplication()
app = ai_service_application.app
lifespan = ai_service_application.lifespan
classify = ai_service_application.classify
