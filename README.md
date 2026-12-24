# AWS DevOps CI/CD Pipeline

An end-to-end DevOps portfolio project that builds, tests, scans, packages, publishes, and deploys a containerized FastAPI application using Jenkins and AWS.

> **Project status:** The pipeline was successfully tested, including deployment to an Amazon EC2 instance and an HTTP health check. The AWS resources used for the demonstration have since been cleaned up to avoid ongoing charges. Follow the deployment guide to recreate the environment when needed.

## What this project demonstrates

- Jenkins declarative CI/CD pipeline on a local Windows machine.
- Docker image build and container-based application testing.
- Automated Python tests and HTTP health verification.
- Trivy image vulnerability scanning.
- SonarQube code analysis and quality-gate wait.
- Amazon ECR image publishing with a Jenkins build-number tag.
- Terraform-managed AWS networking and EC2 infrastructure.
- Remote deployment to EC2 over SSH.
- EC2 instance-role authentication for pulling images from ECR.
- Health verification after deployment.

## Architecture

```mermaid
flowchart TD
    A[Developer pushes code to GitHub] --> B[Jenkins on Windows]
    B --> C[Checkout and validation]
    C --> D[Build Docker image]
    D --> E[Trivy vulnerability scan]
    E --> F[SonarQube analysis and quality gate]
    F --> G[Run container and test health endpoint]
    G --> H[Push tagged image to Amazon ECR]
    H --> I[SSH to Amazon EC2]
    I --> J[EC2 instance role authenticates to ECR]
    J --> K[Pull image and replace application container]
    K --> L[HTTP health check]
```

The pipeline is initiated from Jenkins. The repository contains a `Jenkinsfile`; do not describe this as an automatic GitHub webhook-triggered pipeline unless a webhook or SCM polling trigger is configured and verified.

## Technology stack

| Area | Technology |
|---|---|
| Application | Python, FastAPI, Uvicorn |
| Source control | Git, GitHub |
| CI/CD | Jenkins |
| Containerization | Docker |
| Image registry | Amazon ECR |
| Infrastructure as Code | Terraform |
| Cloud compute/networking | AWS EC2, VPC, subnet, Internet Gateway, route table, security group |
| Image security | Trivy |
| Code quality | SonarQube |
| Testing | Pytest, HTTP health check |
| Deployment | SSH from Jenkins to EC2 |

## Repository layout

```text
.
├── app/
│   ├── __init__.py
│   └── main.py
├── tests/
│   └── test_service.py
├── terraform/
│   ├── README.md
│   ├── versions.tf
│   ├── provider.tf
│   ├── variables.tf
│   ├── networking.tf
│   ├── security.tf
│   ├── compute.tf
│   └── outputs.tf
├── docs/
│   ├── architecture.md
│   ├── deployment-guide.md
│   └── interview-questions.md
├── Dockerfile
├── compose.yaml
├── Jenkinsfile
├── requirements.txt
├── requirements-dev.txt
├── .dockerignore
└── .gitignore
```

The Terraform filenames above are the recommended split for readability. Keep the filenames that actually exist in your working tree; update this tree if your implementation uses a different layout.

## Run locally

Prerequisites: Docker Desktop with Linux containers and Docker Compose v2.

```powershell
git clone https://github.com/RushiD369/aws-devops-cicd-pipeline.git
cd aws-devops-cicd-pipeline

docker compose up --build -d
docker compose ps
Invoke-RestMethod http://localhost:8000/health
```

Expected health response:

```json
{
  "status": "healthy"
}
```

Stop the local application:

```powershell
docker compose down
```

Run Python tests (after installing development dependencies):

```powershell
py -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements-dev.txt
.\.venv\Scripts\python.exe -m pytest -v
```

## Jenkins pipeline stages

1. **Checkout** — retrieves source from GitHub.
2. **Validate Project** — checks required project files and inputs.
3. **Git Information** — records commit/build metadata.
4. **Docker Build** — builds the application image.
5. **Trivy Security Scan** — reports HIGH and CRITICAL findings.
6. **SonarQube Code Analysis** — submits source for static analysis and waits for the configured quality gate.
7. **Run Docker Container** — starts a temporary CI test container.
8. **Application Health Test** — calls the `/health` endpoint.
9. **Push Docker Image to AWS ECR** — publishes an image tagged with the Jenkins build number.
10. **Deploy to AWS EC2** — connects over SSH, pulls the matching ECR tag, replaces the application container, and checks its health endpoint.

**Security-scan behavior:** Trivy is configured with `--severity HIGH,CRITICAL --exit-code 0`. It reports findings but does not fail the pipeline solely because findings exist. Do not claim that this is a blocking security gate.

## Infrastructure and deployment documentation

- [Architecture](docs/architecture.md)
- [Deployment guide](docs/deployment-guide.md)
- [Terraform guide](terraform/README.md)
- [Interview questions and project walkthrough](docs/interview-questions.md)

## Important implementation notes and honest limitations

- Jenkins runs on a local Windows machine; it is not a highly available Jenkins controller.
- The demonstration deploys to one EC2 instance and runs one application container.
- The deployment uses HTTP on port 80; HTTPS/TLS termination is not implemented.
- The current deployment replaces the existing container before the new health check. An automatic rollback mechanism is not implemented.
- Trivy reports HIGH/CRITICAL findings but does not block the build with the current exit-code setting.
- This project does not currently implement Kubernetes, Helm, blue/green deployment, canary deployment, autoscaling, or multi-AZ application hosting.
- AWS resources were destroyed after testing to avoid ongoing cloud charges. Recreate them only when you need a live demonstration and monitor billing.

## AWS cleanup

After a demonstration, remove resources created for this project. From the Terraform directory:

```powershell
terraform state list
terraform plan -destroy
terraform destroy
```

Then verify the ECR repository and any manually created IAM role/instance profile have been removed. Do not delete shared IAM users, keys, or unrelated lab resources. See [deployment guide](docs/deployment-guide.md#cleanup-and-cost-control).

## Author

**Rushikesh Deore**  
DevOps / Cloud Engineering Portfolio Project
