# Deployment Guide

This guide documents the demonstrated workflow. Resource names, account IDs, access keys, public IPs, and private-key paths are intentionally not hard-coded. Use your own current values locally and never commit secrets.

## 1. Prerequisites

- Windows with PowerShell.
- Git and GitHub access.
- Docker Desktop configured for Linux containers.
- Java and Jenkins installed and running locally (the demonstrated Jenkins URL was `http://localhost:8080`).
- Terraform CLI.
- AWS CLI v2 with a named profile configured.
- AWS permissions sufficient to create and destroy only the resources required by this project.
- SonarQube running locally and a scanner configured for Jenkins.
- Trivy installed and available to the Jenkins service account.
- An EC2 SSH key pair for the target instance.

The demonstrated environment used AWS region `us-east-1` and CLI profile `jenkins`. Confirm your current profile and region before running commands.

## 2. Configure Jenkins credentials

Create credentials in **Manage Jenkins → Credentials**. Use IDs that match the Jenkinsfile, or change the Jenkinsfile to match your IDs.

| Credential ID | Jenkins type | Purpose |
|---|---|---|
| `aws-ecr-credentials` | Username with password | AWS access key ID as username and secret access key as password for Jenkins-to-ECR push |
| `ec2-ssh-key` | SSH Username with private key | SSH access to the EC2 instance; demonstrated username was `ec2-user` |
| `sonarqube-token` | Secret text | SonarQube authentication token |

Use least-privilege IAM permissions. Do not paste credentials into source files or terminal transcripts that will be committed.

## 3. Create AWS infrastructure with Terraform

From the repository root:

```powershell
cd .\terraform
terraform init
terraform fmt -check
terraform validate
terraform plan
```

Review the plan carefully, especially public networking, security-group ingress, instance type, and storage. Apply only when you are ready to incur AWS charges:

```powershell
terraform apply
```

Record the EC2 public IP/DNS output securely for the deployment configuration. Do not commit environment-specific values or secrets.

The demonstrated infrastructure included:
- A dedicated VPC and two public subnets.
- Internet Gateway and public route table associations.
- Security group allowing SSH from a restricted source CIDR and HTTP for the demo.
- One Amazon Linux EC2 instance.
- An EC2 instance role with ECR read access.

The exact current Terraform code is authoritative. Review it before applying; this document is not a substitute for inspecting the plan.

## 4. Prepare the EC2 host

Ensure the instance:
- Has Docker installed and running.
- Has the dedicated EC2 instance role attached with ECR read permissions.
- Can reach ECR and the application image registry.
- Allows SSH only from your current trusted public IP/CIDR.
- Allows inbound HTTP only if you need to test the public endpoint.

Verify the instance role from the EC2 host using AWS STS. Do not configure long-lived IAM user access keys on the instance.

## 5. Configure Jenkins job

1. Create a Pipeline job in Jenkins.
2. Configure source retrieval from the GitHub repository, or use the Jenkinsfile from the checked-out workspace.
3. Ensure Jenkins can access Docker, Trivy, the SonarQube server/scanner, AWS CLI, and SSH.
4. Configure the Jenkins credentials listed above.
5. Confirm the Jenkins service account has access to required executables and temporary directories.
6. Run a build and inspect each stage's console output.

In the demonstrated Windows setup, Jenkins ran as LocalSystem. Docker was invoked using its explicit executable path because the service account's PATH did not automatically include the interactive user's Docker path. The SSH temporary private-key file required restrictive ACLs so OpenSSH would accept it.

## 6. Pipeline execution

The Jenkinsfile performs:
1. Checkout.
2. Project validation.
3. Git metadata capture.
4. Docker build.
5. Trivy HIGH/CRITICAL scan.
6. SonarQube analysis and quality-gate wait.
7. Temporary container startup.
8. Application health test.
9. ECR push using the Jenkins build number as the image tag.
10. SSH deployment to EC2 and post-deployment health verification.

The deployment pulls the same build-number tag that Jenkins pushed. On EC2, the instance role is used for ECR authentication.

### Important Trivy setting

The demonstrated command uses `--severity HIGH,CRITICAL --exit-code 0`. This is report-only behavior: the scan displays findings but does not fail the pipeline based only on those findings. Change this deliberately only after deciding the team's vulnerability policy.

## 7. Verify deployment

From the Jenkins console, confirm that all stages completed and the final deployment health check passed.

From PowerShell, test the public endpoint using the current EC2 public IP or DNS:

```powershell
Invoke-RestMethod http://<EC2-PUBLIC-IP>/health
```

Expected response:

```json
{
  "status": "healthy"
}
```

On the EC2 host, verify the running container and image tag:

```bash
docker ps
docker inspect safeai-app --format '{{.Config.Image}}'
```

The tag should match the Jenkins build number that was deployed.

## 8. Troubleshooting notes

### ECR push or pull denied
- Confirm the Jenkins IAM identity has the required ECR push actions for the target repository.
- Confirm the EC2 instance role has ECR read permissions.
- Confirm the repository URI, region, account and image tag match.
- Check that the role is attached to the instance.

### SSH fails
- Confirm the instance is running and reachable.
- Confirm the security group permits SSH from the current public IP/CIDR.
- Confirm the Jenkins SSH credential username and private key.
- On Windows Jenkins, check the temporary key file ACLs and the Jenkins service account's access.

### Docker command not found in Jenkins
- Check which account runs the Jenkins service.
- Ensure that account can access Docker Desktop's CLI and daemon.
- Use an explicit Docker executable path if service PATH differs from the interactive user's PATH.

### Health check fails
- Check container logs with `docker logs safeai-app`.
- Check port mapping and application bind address.
- Confirm the app listens on container port `8000` and the host exposes port `80`.
- Verify the `/health` route locally on the EC2 host before testing externally.

## 9. Cleanup and cost control

After testing, destroy the project infrastructure. Run from the Terraform directory:

```powershell
terraform state list
terraform plan -destroy
terraform destroy
```

If Terraform state is empty, it does not prove that manually created resources are absent. Verify in the AWS Console and/or with appropriately permissioned CLI commands:
- EC2 instances and attached EBS volumes.
- VPC, subnets, route tables, Internet Gateway and security groups created for this project.
- NAT Gateways and Elastic IP allocations.
- ECR repository and stored images.
- The project-specific EC2 IAM role and instance profile.
- Any load balancers, RDS databases, snapshots or other resources if you created them.

Delete only resources dedicated to this project. Preserve shared IAM users, access keys, SSH key pairs, and unrelated lab resources unless you have verified they are unused.

Check AWS Billing after cleanup. Deletion prevents future resource usage charges but does not reverse charges already accrued. Local Jenkins, SonarQube and Docker do not by themselves create AWS charges.
