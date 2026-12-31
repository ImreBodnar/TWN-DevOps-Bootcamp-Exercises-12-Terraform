terraform {
  backend "s3" {
    bucket = "twn-e12-tf-bucket"
    key    = "twn-e12/state.tfstate"
    region = "eu-north-1"
  }
}

provider "aws" {
  region = var.aws_region
}

data "aws_availability_zones" "available_azs" {}

module "twn-e12-vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "6.9.0"

  name = var.vpc_name
  cidr = var.vpc_cidr_block

  azs             = data.aws_availability_zones.available_azs.names
  private_subnets = var.private_subnet_cidr_blocks
  public_subnets  = var.public_subnet_cidr_blocks

  enable_nat_gateway   = true
  single_nat_gateway   = true
  enable_dns_hostnames = true
  enable_vpn_gateway   = true

  tags = {
    "kubernetes.io/cluster/${var.cluster_name}" = "shared"
    Terraform                                   = "true"
    Environment                                 = var.environment_name
    TwnExercise                                 = "12"
  }

  public_subnet_tags = {
    "kubernetes.io/cluster/${var.cluster_name}" = "shared"
    "kubernetes.io/role/elb"                    = 1
    Terraform                                   = "true"
    Environment                                 = var.environment_name
    TwnExercise                                 = "12"
  }

  private_subnet_tags = {
    "kubernetes.io/cluster/${var.cluster_name}" = "shared"
    "kubernetes.io/role/internal-elb"           = 1
    Terraform                                   = "true"
    Environment                                 = var.environment_name
    TwnExercise                                 = "12"
  }
}