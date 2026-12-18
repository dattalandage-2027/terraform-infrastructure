variable "aws_region" {
  description = "AWS region where the EC2 instance will be created."
  type        = string
  default     = "ap-south-1"
}

variable "project_name" {
  description = "Short name used in resource names and tags."
  type        = string
  default     = "cloudarchitect"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{2,19}$", var.project_name))
    error_message = "project_name must be 3-20 lowercase letters, numbers, or hyphens and start with a letter."
  }
}

variable "environment" {
  description = "Environment name used in resource tags."
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "test", "stage", "prod"], var.environment)
    error_message = "environment must be one of: dev, test, stage, prod."
  }
}

variable "instance_type" {
  description = "EC2 instance type. Confirm current pricing and Free Tier eligibility for your account s and region."
  type        = string
  default     = "t3.micro"
}

variable "key_pair_name" {
  description = "Existing EC2 key pair name for SSH access. Create it in the selected AWS region first."
  type        = string

  validation {
    condition     = var.key_pair_name != null && length(trimspace(var.key_pair_name)) > 0
    error_message = "key_pair_name must be the name of an existing EC2 key pair."
  }
}

variable "ssh_allowed_cidr" {
  description = "Single trusted IPv4 CIDR allowed to SSH, preferably your public IP with /32."
  type        = string

  validation {
    condition     = can(cidrhost(var.ssh_allowed_cidr, 0))
    error_message = "ssh_allowed_cidr must be a valid IPv4 CIDR, such as 203.0.113.10/32."
  }
}

variable "associate_public_ip" {
  description = "Whether to assign a public IPv4 address. Set false when using private networking or Session Manager."
  type        = bool
  default     = true
}

