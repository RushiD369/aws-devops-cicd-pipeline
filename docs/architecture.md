# Architecture

## End-to-end flow

1. Source code is maintained in GitHub.
2. Jenkins, running locally on Windows, checks out the repository.
3. Jenkins validates the project and builds the Docker image.
4. Trivy scans the image for HIGH and CRITICAL vulnerabilities.
5. SonarQube performs code analysis; Jenkins waits for the configured quality gate.
6. Jenkins runs a temporary container and verifies the `/health` endpoint.
7. Jenkins authenticates to Amazon ECR using its configured Jenkins credential and pushes an image tagged with the Jenkins build number.
8. Jenkins connects to the EC2 host over SSH.
9. The EC2 instance uses its attached IAM role to authenticate to ECR and pull the same image tag.
10. The deployment replaces the running application container and checks `http://localhost/health` on the instance.

## Trust boundaries and credentials

- Jenkins ECR credentials are stored in the Jenkins Credentials Store, not in the Jenkinsfile.
- The EC2 instance uses an IAM instance role with ECR read permissions; long-lived AWS access keys should not be stored on the EC2 host.
- The EC2 SSH private key is stored as a Jenkins SSH credential. The pipeline creates a temporary key file with restrictive Windows ACLs for the SSH invocation.
- Do not commit `.pem` files, AWS access keys, secret keys, SonarQube tokens, Terraform state, or `.tfvars` containing secrets.

## Network outline

The demonstration Terraform configuration created a VPC with public subnets, an Internet Gateway, routing, a security group, and an EC2 instance. SSH ingress was restricted to a source CIDR and HTTP ingress was open for the demo endpoint. Review the actual security-group rules in your Terraform files before recreating the environment; do not assume an old public IP/CIDR remains valid.

## Scope

This is a learning/portfolio architecture, not a production reference architecture. It uses one EC2 host, one application container, HTTP, and a local Jenkins controller. It does not provide multi-AZ application availability, load balancing, TLS, automated rollback, or horizontal scaling.
