variable "aws_region" {
  description = "AWS region for the private lab deployment."
  type        = string
  default     = "us-east-2"
}

variable "name_prefix" {
  description = "Prefix used for resource names and tags."
  type        = string
  default     = "paperclip"
}

variable "instance_type" {
  description = "EC2 instance type for the Paperclip host."
  type        = string
  default     = "t3.small"
}

variable "root_volume_size" {
  description = "Size in GB for the encrypted root EBS volume."
  type        = number
  default     = 30
}

variable "allowed_cidr" {
  description = "Single operator CIDR allowed to reach SSH and Paperclip, for example 203.0.113.10/32."
  type        = string
}

variable "public_key" {
  description = "Optional SSH public key contents. Leave empty to skip AWS key pair creation."
  type        = string
  default     = ""
}

variable "openai_api_key_secret_arn" {
  description = "Optional ARN of a Secrets Manager secret containing the OpenAI API key."
  type        = string
  default     = ""
}

variable "anthropic_api_key_secret_arn" {
  description = "Optional ARN of a Secrets Manager secret containing the Anthropic API key."
  type        = string
  default     = ""
}
