# Interview Walkthrough and Questions

## 60–90 second project explanation

"I built an end-to-end CI/CD pipeline for a small FastAPI application. The source is maintained in GitHub, and Jenkins runs on my Windows machine. The pipeline checks out the code, validates the project, builds a Docker image, scans it with Trivy, and runs SonarQube analysis with a quality-gate check. It then starts a temporary container and verifies the health endpoint. If those stages pass, Jenkins tags the image with the build number and pushes it to Amazon ECR. Jenkins connects to an EC2 instance over SSH, where the instance role is used to authenticate to ECR and pull the same image tag. The deployment replaces the application container and verifies `/health`. I provisioned the AWS network and EC2 infrastructure using Terraform. After testing, I destroyed the cloud resources to avoid ongoing charges."

## Questions and concise answers

### 1. Why did you use Jenkins?
Jenkins gave me a configurable pipeline with separate stages for build, testing, scanning, publishing and deployment. It also integrates with Docker, SonarQube, Trivy and AWS CLI.

### 2. What happens when a developer changes the code?
The repository is checked out by the Jenkins pipeline when the job is run. The pipeline builds and validates a new image, publishes it with a unique build-number tag, and deploys that exact tag. Do not claim webhook automation unless it is configured.

### 3. Why Docker?
Docker packages the application and its runtime dependencies into a consistent image, reducing differences between test and deployment environments.

### 4. Why use ECR?
Amazon ECR is a managed container registry. Jenkins pushes versioned images to ECR, and the EC2 host pulls the image needed for deployment.

### 5. How did EC2 authenticate to ECR?
I attached an IAM role to the EC2 instance with ECR read permissions. The AWS CLI on the instance obtains temporary credentials from the instance metadata service; I did not need to store long-lived AWS keys on the host.

### 6. How did you secure Jenkins credentials?
I stored AWS credentials, the SSH private key and the SonarQube token in Jenkins Credentials and referenced them by credential ID from the pipeline. I did not hard-code secrets in the Jenkinsfile.

### 7. What does Trivy do?
Trivy scans the container image for known vulnerabilities. In this implementation it reports HIGH and CRITICAL findings, but `--exit-code 0` means findings alone do not fail the build. I would make the policy blocking only after agreeing on severity thresholds and remediation rules.

### 8. What does SonarQube do?
SonarQube performs static code analysis and reports code-quality and maintainability findings. Jenkins waits for the configured quality gate before proceeding.

### 9. How did you verify the deployment?
The pipeline checks the application health endpoint after starting the container on EC2. I also verified the running container and image tag on the host and tested the public HTTP health endpoint.

### 10. What is the role of Terraform?
Terraform defines the AWS networking and compute infrastructure as code. It makes the environment repeatable and lets me review planned changes before applying them.

### 11. What happens if the new container is unhealthy?
The current implementation detects the failed health check and fails the pipeline, but it does not automatically restore the previous container. An improvement would be to retain the previous image/container and implement a tested rollback procedure.

### 12. Is this production-ready?
No. It is a portfolio implementation on one EC2 host with local Jenkins and HTTP. Production hardening would include TLS, a managed or highly available CI controller, stronger deployment/rollback strategy, centralized monitoring and logging, least-privilege review, and a resilient multi-AZ architecture.

### 13. How would you improve the pipeline?
I would add webhook-triggered builds, unit-test reporting, policy-based blocking vulnerability gates, artifact provenance, HTTPS, deployment approval, automated rollback, and monitoring/alerting.

## Troubleshooting story: ECR authorization

"During setup, the image push/pull failed because the IAM identity did not have all the ECR actions required for the operation. I checked the denied action and repository ARN, updated the least-privilege policy for the correct identity, and reran the pipeline. I also separated the permissions: Jenkins needed push permissions, while the EC2 instance role needed pull permissions. That helped avoid placing long-lived AWS credentials on the EC2 host."

Only describe the exact fix you personally performed and can explain. Do not claim a policy was least-privilege unless its actions and resources were actually reviewed.

## Be accurate about scope

Do not claim Kubernetes, Helm, blue/green, canary, autoscaling, multi-AZ application availability, TLS, or automatic rollback as implemented features. They can be discussed as future improvements.
