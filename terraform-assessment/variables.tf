variable "region" {
  description = "AWS region to deploy resources into"
  type        = string
  default     = "us-east-1"
}

variable "web_instance_type" {
  description = "EC2 instance type for web servers"
  type        = string
  default     = "t3.micro"
}

variable "db_instance_type" {
  description = "EC2 instance type for the database server"
  type        = string
  default     = "t3.small"
}

variable "bastion_instance_type" {
  description = "EC2 instance type for the bastion host"
  type        = string
  default     = "t3.micro"
}

variable "key_pair_name" {
  description = "Name of the existing AWS key pair (optional - leave as null if using only password auth)"
  type        = string
  default     = null
}

variable "my_ip_address" {
  description = "Your current public IP address in CIDR notation (e.g. 105.119.26.222/32). Used to restrict SSH access to the Bastion host."
  type        = string
  validation {
    condition     = can(cidrhost(var.my_ip_address, 0))
    error_message = "my_ip_address must be a valid CIDR block (e.g. 105.119.26.222/32)."
  }
}

variable "ssh_web_password" {
  description = "Password for the 'techcorpweb' user used for SSH from Bastion to Web/DB servers"
  type        = string
  sensitive   = true
}

variable "ssh_db_password" {
  description = "Password for the 'techcorpdb' user used for SSH from Bastion to Web/DB servers"
  type        = string
  sensitive   = true
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}