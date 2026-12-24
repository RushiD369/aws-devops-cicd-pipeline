# Terraform Infrastructure

This directory provisions the AWS infrastructure used for the EC2 deployment demonstration.

## Resources in the demonstrated configuration

- Dedicated VPC (`10.20.0.0/16`).
- Two public subnets (`10.20.1.0/24` and `10.20.2.0/24`) in separate availability zones.
- Internet Gateway.
- Public route table and subnet associations.
- Security group with restricted SSH ingress and HTTP ingress for the demo.
- One Amazon Linux EC2 instance (`t3.micro` in the demonstrated run).
- Encrypted gp3 root volume and IMDSv2 requirement.
- Outputs for network identifiers and EC2 public connection information.

Check the Terraform source files in this directory for the exact current resource definitions. Do not assume these values are still suitable for a new deployment.

## Prerequisites

- Terraform CLI.
- AWS CLI v2.
- An AWS CLI profile with the minimum required permissions.
- A valid EC2 key pair name if the Terraform configuration requires one.

The demonstrated AWS region was `us-east-1` and the profile was `jenkins`.

## Commands

```powershell
terraform init
terraform fmt -check
terraform validate
terraform plan
terraform apply
```

Review the plan before applying. AWS resources can incur charges.

To remove the infrastructure:

```powershell
terraform plan -destroy
terraform destroy
```

## State and safety

- Do not commit `terraform.tfstate`, `terraform.tfstate.backup`, `.terraform/`, crash logs, or secret-bearing `.tfvars` files.
- Store state securely if the project is extended beyond a local demonstration.
- Do not manually delete resources while expecting Terraform state to remain accurate. If resources are deleted outside Terraform, refresh/reconcile state before the next apply.
- An empty `terraform state list` means Terraform currently tracks no resources in that state; it is not a complete inventory of the AWS account.
- Use least-privilege IAM permissions and avoid broad administrator policies solely to make a demo work.
