variable "region" {
  description = "The AWS region to create resources in."
  type        = string
  default     = "ap-southeast-7" // Thailand (Bangkok) region
}

variable "vpc_id" {
  description = "VPC ID"
  type        = string
  default = "value"
}

variable "instance_type" {
  description = "The type of EC2 instance to create."
  type        = string
  default     = "t3.micro"
}

variable "db_instance_type" {
  description = "The class of the RDS instance."
  type        = string
  default     = "t3.small"
}

variable "db_volumne_size" {
  description = "Root volume size (GB) for DB instances"
  type        = number
  default     = 20
}

variable "db_volumme_type" {
  description = "Root volume type for DB instances"
  type        = string
  default     = "gp3"
}

variable "key_name" {
  description = "The name of the key pair to use for the EC2 instance"
  type        = string
  default     = "rio"
}