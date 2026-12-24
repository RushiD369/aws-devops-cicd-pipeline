# SafeAI Assignment - Dockerized FastAPI Service

A lightweight HTTP service built with **FastAPI** and **Uvicorn**, packaged with Docker and managed using Docker Compose.

This project demonstrates containerization, automated endpoint testing, Docker health checks, non-root container execution, and automatic container restart recovery.

## Features

- FastAPI HTTP service with two endpoints.
- Docker image built using `python:3.12-slim`.
- Docker Compose deployment.
- Container health check.
- Automatic restart policy (`unless-stopped`).
- Non-root container execution.
- Automated tests using Pytest.
- Localhost-only port binding.

## Architecture

```mermaid
flowchart TD
    A[Local Machine] --> B[Docker Compose]
    B --> C[FastAPI Container]
    C --> D[Uvicorn Server]
    D --> E[GET /]
    D --> F[GET /health]
    G[Docker Health Check] --> F
    H[Pytest Test Suite] --> E
    H --> F
```

## Technology Stack

| Component | Technology |
|---|---|
| Application | Python |
| API Framework | FastAPI |
| ASGI Server | Uvicorn |
| Containerization | Docker |
| Container Management | Docker Compose |
| Testing | Pytest |
| API Test Client | HTTPX |
| Base Image | Python 3.12 Slim |

## Project Structure

```text
SafeAI-Assignment/
├── app/
│   ├── __init__.py
│   └── main.py
├── tests/
│   └── test_service.py
├── .dockerignore
├── .gitignore
├── compose.yaml
├── Dockerfile
├── README.md
├── requirements.txt
└── requirements-dev.txt
```

## API Endpoints

| Method | Endpoint | Description |
|---|---|---|
| GET | `/` | Returns service information |
| GET | `/health` | Returns application health status |

### Health endpoint

Request:

```http
GET /health
```

Response:

```json
{
  "status": "healthy"
}
```

### Root endpoint

Request:

```http
GET /
```

Response:

```json
{
  "service": "safeai-assignment",
  "message": "Service is running."
}
```

## Prerequisites

- Windows with Docker Desktop installed and running.
- Docker Desktop configured for Linux containers.
- Docker Compose v2 or later.
- Python 3.12 or a compatible version for local testing.

## Run the Application

Clone the repository:

```powershell
git clone https://github.com/RushiD369/SafeAI-Assignment.git
cd SafeAI-Assignment
```

Build and start the application:

```powershell
docker compose up --build -d
```

Check the container:

```powershell
docker compose ps
```

Expected status:

```text
Up (healthy)
```

The application is available at:

- http://localhost:8000/
- http://localhost:8000/health
- http://localhost:8000/docs

The service is bound to `127.0.0.1:8000`, so it is accessible only from the local machine by default.

## Verify Application Health

Run:

```powershell
Invoke-RestMethod http://localhost:8000/health
```

Expected response:

```text
status
------
healthy
```

Inspect Docker health status:

```powershell
docker inspect safeai-assignment-api --format '{{.State.Status}} / {{.State.Health.Status}}'
```

Expected:

```text
running / healthy
```

## Run Automated Tests

Create a Python virtual environment:

```powershell
py -3.14 -m venv .venv
```

Install development dependencies:

```powershell
.\.venv\Scripts\python.exe -m pip install -r requirements-dev.txt
```

Execute tests:

```powershell
.\.venv\Scripts\python.exe -m pytest -v
```

The test suite verifies:

- Health endpoint returns HTTP 200 and the expected response.
- Root endpoint returns HTTP 200 and the expected service information.

## Container Restart Recovery

The Compose configuration uses:

```yaml
restart: unless-stopped
```

This policy restarts the container when its main process exits, unless the container has been explicitly stopped.

To verify restart recovery:

```powershell
$before = docker inspect safeai-assignment-api --format '{{.RestartCount}}'

docker exec safeai-assignment-api sh -c 'kill -TERM 1'

Start-Sleep -Seconds 5

docker compose ps

$after = docker inspect safeai-assignment-api --format '{{.RestartCount}}'

"Restart count: $before -> $after"

Invoke-RestMethod http://localhost:8000/health
```

Successful recovery is indicated by:

- Container returns to running state.
- Restart count increases.
- Health check returns healthy.
- API responds successfully.

**Important:** Docker health checks report container health. They do not, by themselves, trigger a restart when a container becomes unhealthy. The restart policy responds to the main process exiting.

## Stop the Application

```powershell
docker compose down
```

## Security and Implementation Notes

- The container runs as a non-root user with UID/GID `10001`.
- The Docker health check uses Python's standard library.
- No database or cloud account is required.
- Runtime dependencies are pinned in `requirements.txt`.
- Pytest and HTTPX are development dependencies only.
- `.dockerignore` excludes local virtual environments, Python caches and temporary files.
- `.gitignore` excludes local-only files, environment variables, caches and temporary files.
- The application port is bound to localhost rather than all network interfaces.

## Verification Record

Verification performed on **14 December 2026**.

| Verification | Result |
|---|---|
| Python automated tests | 2 passed |
| Health endpoint test | Passed |
| Root endpoint test | Passed |
| Docker container status | Running |
| Docker health check | Healthy |
| Live `/health` request | Passed |
| Container restart recovery | Verified |
| Restart count after recovery | 1 |

The test run reported one `StarletteDeprecationWarning` concerning the use of HTTPX with `starlette.testclient`. Both tests passed; dependency compatibility should be reviewed in a future update.

## Future Improvements

- Add CI/CD automation using GitHub Actions.
- Add structured application logging.
- Add more API and integration tests.
- Add metrics and monitoring with Prometheus and Grafana.
- Add automated security and dependency scanning.
- Automatic CI trigger test

---

**Author:** Rushikesh Deore

**Project:** SafeAI DevOps Assignment

