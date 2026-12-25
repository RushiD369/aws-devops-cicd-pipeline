
variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "vpc_cidr" {
  description = "CIDR block for SafeAI VPC"
  type        = string
  default     = "10.20.0.0/16"
}
