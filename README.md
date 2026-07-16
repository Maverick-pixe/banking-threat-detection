# Banking Privileged Access Misuse & Insider Threat Detection System

This multi-service hackathon MVP includes:
- `docker-compose.yml` for PostgreSQL 15
- `backend-api/` Spring Boot 3.2, Java 21, layered architecture
- `ai-engine/` FastAPI service with Isolation Forest model training
- `frontend-dashboard/` React + Vite + Tailwind analytics console

## Prerequisites
- Docker Desktop or Docker CLI
- Java 21 SDK
- Maven
- Python 3.11+
- Node.js 20+

## Setup and Run

### 1. Start PostgreSQL

```bash
cd d:/Banking-project
docker compose up -d
```

### 2. Start AI Engine

```bash
cd d:/Banking-project/ai-engine
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
uvicorn main:app --host 0.0.0.0 --port 8000
```

### 3. Start Backend API

```bash
cd d:/Banking-project/backend-api
mvn clean package
mvn spring-boot:run
```

### 4. Start Frontend Dashboard

```bash
cd d:/Banking-project/frontend-dashboard
npm install
npm run dev
```

## Demo Workflow

### Ingest a Threat Event

```bash
curl -X POST http://localhost:8080/api/threats/ingest \
  -H "Content-Type: application/json" \
  -d '{
    "operatorId": "op-007",
    "action": "export_sensitive_records",
    "sourceIp": "10.0.12.77",
    "geolocation": "remote-offshore",
    "timestamp": "2026-07-16T02:15:00",
    "payloadSize": 24000,
    "privileged": true
  }'
```

### View Latest Logs

```bash
curl http://localhost:8080/api/threats/logs
```

### View Active Alerts

```bash
curl http://localhost:8080/api/threats/alerts
```

## Notes
- `backend-api` stores logs and alerts in PostgreSQL.
- The backend aggregates rule-based and ML anomaly risk scores.
- If composite risk exceeds 40, an alert is persisted.
- The AI engine trains the Isolation Forest model automatically if `model.joblib` is missing.
