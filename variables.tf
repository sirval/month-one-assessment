variable "region" {
  description = "AWS region to deploy into"
  type        = string
  default     = "us-east-1"
}

variable "environment" {
  description = "Environment tag"
  type        = string
  default     = "dev"
}

variable "admin_ip" {
  description = "Your public IP in CIDR format"
  type        = string
}

variable "bastion_instance_type" {
  description = "Instance type for Bastion Host"
  type        = string
  default     = "t3.micro"
}

variable "web_instance_type" {
  description = "Instance type for Web Servers"
  type        = string
  default     = "t3.micro"
}

variable "db_instance_type" {
  description = "Instance type for Database Server"
  type        = string
  default     = "t3.small"
}

variable "key_pair_name" {
  description = "EC2 Key Pair name (optional)"
  type        = string
  default     = ""
}

variable "ssh_username" {
  description = "Username for SSH access"
  type        = string
  default     = "techcorp-admin"
}

variable "ssh_password" {
  description = "Password for SSH access"
  type        = string
  sensitive   = true
}