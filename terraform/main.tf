
terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region  = var.aws_region
  profile = "jenkins"
}

# Get available Availability Zones
data "aws_availability_zones" "available" {
  state = "available"
}

# Create VPC
resource "aws_vpc" "safeai_vpc" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name        = "safeai-vpc"
    Environment = "learning"
  }
}

# Internet Gateway
resource "aws_internet_gateway" "safeai_igw" {
  vpc_id = aws_vpc.safeai_vpc.id

  tags = {
    Name = "safeai-igw"
  }
}

# First public subnet
resource "aws_subnet" "public_1" {
  vpc_id                  = aws_vpc.safeai_vpc.id
  cidr_block              = "10.20.1.0/24"
  availability_zone       = data.aws_availability_zones.available.names[0]
  map_public_ip_on_launch = true

  tags = {
    Name = "safeai-public-subnet-1"
  }
}

# Second public subnet
resource "aws_subnet" "public_2" {
  vpc_id                  = aws_vpc.safeai_vpc.id
  cidr_block              = "10.20.2.0/24"
  availability_zone       = data.aws_availability_zones.available.names[1]
  map_public_ip_on_launch = true

  tags = {
    Name = "safeai-public-subnet-2"
  }
}

# Public route table
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.safeai_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.safeai_igw.id
  }

  tags = {
    Name = "safeai-public-route-table"
  }
}

# Associate first subnet
resource "aws_route_table_association" "public_1" {
  subnet_id      = aws_subnet.public_1.id
  route_table_id = aws_route_table.public.id
}

# Associate second subnet
resource "aws_route_table_association" "public_2" {
  subnet_id      = aws_subnet.public_2.id
  route_table_id = aws_route_table.public.id
}

# Security Group for SafeAI Application Server
resource "aws_security_group" "safeai_sg" {
  name        = "safeai-app-sg"
  description = "Allow SSH from trusted IP and HTTP from internet"
  vpc_id      = aws_vpc.safeai_vpc.id

  # SSH access - only from my public IP
  ingress {
    description = "SSH from trusted IP"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["103.170.215.247/32"]
  }

  # HTTP access - public website traffic
  ingress {
    description = "HTTP access"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Allow outbound traffic
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "safeai-app-sg"
    Environment = "learning"
  }
}


# Find the latest Amazon Linux 2023 AMI
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# Create one low-cost EC2 instance
resource "aws_instance" "safeai_server" {
  ami                         = data.aws_ami.amazon_linux.id
  instance_type               = "t3.micro"
  subnet_id                   = aws_subnet.public_1.id
  vpc_security_group_ids      = [aws_security_group.safeai_sg.id]
  key_name                    = "Module1-L1"
  associate_public_ip_address = true

  monitoring = false

  credit_specification {
    cpu_credits = "standard"
  }

  root_block_device {
    volume_size           = 8
    volume_type           = "gp3"
    encrypted             = true
    delete_on_termination = true
  }

  metadata_options {
    http_tokens = "required"
  }

  tags = {
    Name        = "safeai-ec2-server"
    Environment = "learning"
  }
}
