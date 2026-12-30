variable "aws_region" {
  type    = string
  default = "eu-central-1"
}

variable "vpc_cidr_block" {
  type    = string
  default = "10.0.0.0/16"
}

variable "private_subnet_cidr_blocks" {
  type    = list(string)
  default = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
}

variable "public_subnet_cidr_blocks" {
  type    = list(string)
  default = ["10.0.4.0/24", "10.0.5.0/24", "10.0.6.0/24"]
}

variable "vpc_name" {
  type    = string
  default = "eks-vpc"
}

variable "cluster_name" {
  type    = string
  default = "eks-cluster"
}

variable "environment_name" {
  type    = string
  default = "TEST"
}

variable "instance_type" {
  type    = string
  default = "t3.small"
}

variable "minimum_size" {
  type    = number
  default = 1
}

variable "maximum_size" {
  type    = number
  default = 3
}

variable "desired_size" {
  type    = number
  default = 1
}

variable "mysql_root_password" {
  type      = string
  sensitive = true
}

variable "mysql_password" {
  type      = string
  sensitive = true
}