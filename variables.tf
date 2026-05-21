variable "region" {
  description = "The AWS region to create resources in."
  type        = string
  default     = "ap-southeast-7" // Thailand (Bangkok) region
}

variable "project_name" {
  description = "Project name used to tag resources."
  type        = string
  default     = "magellan"
}

variable "instance_type" {
  description = "The type of EC2 instance to create."
  type        = string
  default     = "t3.micro"
}

variable "db_instance_type" {
  description = "The class of the DB EC2 instance."
  type        = string
  default     = "t3.small"
}

variable "db_volumne_size" {
  description = "Root volume size (GB) for DB instance"
  type        = number
  default     = 30
}

variable "db_volumme_type" {
  description = "Root volume type for DB instance"
  type        = string
  default     = "gp3"
}

variable "key_name" {
  description = "The name of the key pair to use for the EC2 instance"
  type        = string
  default     = "rio"
}

variable "allowed_ssh_ip" {
  description = "CIDR allowed for SSH access (e.g. 1.2.3.4/32)"
  type        = string
}

variable "allowed_postgres_ip" {
  description = "CIDR allowed to connect to PostgreSQL (e.g. backend server IP)"
  type        = string
}

variable "db_name" {
  description = "PostgreSQL database name to create"
  type        = string
  default     = "myapp"
}

variable "db_user" {
  description = "PostgreSQL user to create"
  type        = string
  default     = "myuser"
}

variable "db_password" {
  description = "PostgreSQL user password"
  type        = string
  sensitive   = true
}
