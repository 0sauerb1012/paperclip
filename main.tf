terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

locals {
  secrets_manager_arns = compact([
    var.openai_api_key_secret_arn,
    var.anthropic_api_key_secret_arn,
  ])

  common_tags = {
    Project     = "paperclip"
    Environment = "lab"
    ManagedBy   = "terraform"
  }
}

data "aws_iam_policy_document" "ec2_assume_role" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

data "aws_iam_policy_document" "secrets_access" {
  count = length(local.secrets_manager_arns) > 0 ? 1 : 0

  statement {
    sid       = "AllowReadConfiguredPaperclipSecrets"
    actions   = ["secretsmanager:GetSecretValue"]
    resources = local.secrets_manager_arns
  }
}

data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  filter {
    name   = "root-device-type"
    values = ["ebs"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }
}

resource "aws_vpc" "this" {
  cidr_block           = "10.42.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-vpc"
  })
}

resource "aws_internet_gateway" "this" {
  vpc_id = aws_vpc.this.id

  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-igw"
  })
}

resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.this.id
  cidr_block              = "10.42.1.0/24"
  map_public_ip_on_launch = true

  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-public-subnet"
  })
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.this.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.this.id
  }

  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-public-rt"
  })
}

resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

resource "aws_security_group" "paperclip" {
  name        = "${var.name_prefix}-sg"
  description = "Private lab access for Paperclip operator traffic only"
  vpc_id      = aws_vpc.this.id

  # First-pass private lab deployment: only the operator CIDR can reach SSH and Paperclip.
  ingress {
    description = "SSH from operator CIDR"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.allowed_cidr]
  }

  ingress {
    description = "Paperclip UI from operator CIDR"
    from_port   = 3100
    to_port     = 3100
    protocol    = "tcp"
    cidr_blocks = [var.allowed_cidr]
  }

  egress {
    description = "Allow outbound internet access for package installs and container pulls"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-sg"
  })
}

resource "aws_key_pair" "this" {
  count      = var.public_key != "" ? 1 : 0
  key_name   = "${var.name_prefix}-key"
  public_key = var.public_key

  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-key"
  })
}

resource "aws_iam_role" "paperclip_instance" {
  name               = "${var.name_prefix}-ec2-role"
  assume_role_policy = data.aws_iam_policy_document.ec2_assume_role.json

  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-ec2-role"
  })
}

resource "aws_iam_role_policy" "paperclip_secrets" {
  count  = length(local.secrets_manager_arns) > 0 ? 1 : 0
  name   = "${var.name_prefix}-secrets-read"
  role   = aws_iam_role.paperclip_instance.id
  policy = data.aws_iam_policy_document.secrets_access[0].json
}

resource "aws_iam_instance_profile" "paperclip" {
  name = "${var.name_prefix}-instance-profile"
  role = aws_iam_role.paperclip_instance.name
}

resource "aws_instance" "paperclip" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.public.id
  vpc_security_group_ids      = [aws_security_group.paperclip.id]
  associate_public_ip_address = true
  key_name                    = var.public_key != "" ? aws_key_pair.this[0].key_name : null
  iam_instance_profile        = aws_iam_instance_profile.paperclip.name

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  user_data = templatefile("${path.module}/user_data.sh.tftpl", {
    aws_region                   = var.aws_region
    openai_api_key_secret_arn    = var.openai_api_key_secret_arn
    anthropic_api_key_secret_arn = var.anthropic_api_key_secret_arn
  })

  root_block_device {
    volume_size           = var.root_volume_size
    volume_type           = "gp3"
    encrypted             = true
    delete_on_termination = true
  }

  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-instance"
  })
}
