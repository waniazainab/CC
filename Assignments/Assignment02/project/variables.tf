variable "aws_region" {
  description = "AWS region"
  type        = string
}
variable "availability_zone" {
  description = "Subnet availability zone"
  type        = string
}
variable "ami_id" {
  description = "Amazon Linux 2023 AMI ID"
  type        = string
}
variable "vpc_cidr_block" {
  description = "VPC CIDR block"
  type        = string
  validation {
    condition     = can(cidrhost(var.vpc_cidr_block, 0))
    error_message = "vpc_cidr_block must be a valid CIDR."
  }
}
variable "subnet_cidr_block" {
  description = "Public subnet CIDR inside the VPC"
  type        = string
  validation {
    condition = can(cidrhost(var.subnet_cidr_block, 0)) && try(
      tonumber(split("/", var.subnet_cidr_block)[1]) >= tonumber(split("/", var.vpc_cidr_block)[1]) &&
      cidrhost("${cidrhost(var.subnet_cidr_block, 0)}/${split("/", var.vpc_cidr_block)[1]}", 0) == cidrhost(var.vpc_cidr_block, 0),
    false)
    error_message = "subnet_cidr_block must be a valid CIDR inside the VPC CIDR."
  }
}
variable "env_prefix" {
  description = "Prefix for resource names"
  type        = string
}
variable "instance_type" {
  description = "EC2 instance type"
  type        = string
}
variable "public_key" {
  description = "Path to the SSH public key"
  type        = string
}
variable "backend_servers" {
  description = "Apache backend servers"
  type = list(object({
    name        = string
    suffix      = string
    script_path = string
  }))
  validation {
    condition     = length(var.backend_servers) == 3 && toset([for s in var.backend_servers : s.name]) == toset(["web-1", "web-2", "web-3"])
    error_message = "Names must be web-1, web-2 and web-3."
  }
}
