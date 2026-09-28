# PakistanOne AI service

A standalone FastAPI microservice that classifies a short citizen message into one government `serviceId`. It has no database and exposes only `POST /classify`. FastAPI documentation and OpenAPI routes are disabled intentionally for the v1 single-endpoint scope.

## Setup and training

The project-local `.venv` keeps the AI dependencies installed between runs.
On a new computer, run this one-time setup from
`backend/services/ai-service` in Windows PowerShell:

```powershell
.\setup.ps1
```

`requirements-lock.txt` records the exact tested dependency versions. The
shorter `requirements.txt` remains the maintainers' compatible version range.

Training is only required when `data/intents.csv` changes or model artifacts
are missing:

```powershell
.\.venv\Scripts\python.exe train.py
```

Training reads `data/intents.csv`, prints held-out evaluation metrics, and writes:

- `model/classifier.joblib`
- `model/vectorizer.joblib`

## Run

Port 5004 was confirmed free when this service was created.

```powershell
.\run.ps1
```

Starting the service does not reinstall dependencies or retrain the model.

Example request:

```powershell
Invoke-RestMethod -Method Post -Uri http://127.0.0.1:5004/classify `
  -ContentType 'application/json' `
  -Body '{"text":"mera cnic kho gaya hai"}'
```

Response shape:

```json
{
  "serviceId": "cnic-replacement",
  "confidence": 0.82
}
```

## Add or replace training examples

`data/intents.csv` is UTF-8 and has exactly two columns: `text,serviceId`. The included English, Urdu and Roman Urdu phrases are a provisional starter dataset, not final linguistic research data. Review them and replace or expand them with the approved phrases before treating model quality as production-ready.

When editing the dataset:

1. Use only one citizen phrase per row.
2. Use one of the existing government-service `serviceId` values exactly.
3. Keep classes balanced, with at least 15–20 varied phrases per service.
4. Include natural English, Urdu and Roman Urdu wording, spelling variation and short conversational requests.
5. Do not include real names, CNIC numbers, phone numbers or other personal data.
6. Run `python train.py` again and review the held-out accuracy and per-class report.
7. Restart Uvicorn so it loads the new artifacts.

This starter classifier always returns its most likely class. Confidence rejection and integration behavior belong in the government-service assistant stage, not this microservice.
