provider "aws" {
  region = "us-east-1"
}

module "vpc" {
  source = "../.."

  name       = "nike"
  cidr_block = "10.0.0.0/16"

  public_subnets = {
    a = { cidr_block = "10.0.0.0/24", availability_zone = "us-east-1a" }
    b = { cidr_block = "10.0.1.0/24", availability_zone = "us-east-1b" }
    c = { cidr_block = "10.0.2.0/24", availability_zone = "us-east-1c" }
  }
  private_subnets = {
    a = { cidr_block = "10.0.10.0/24", availability_zone = "us-east-1a" }
    b = { cidr_block = "10.0.11.0/24", availability_zone = "us-east-1b" }
    c = { cidr_block = "10.0.12.0/24", availability_zone = "us-east-1c" }
  }

  enable_nat_gateway = true
  single_nat_gateway = true
  enable_s3_endpoint = true
  enable_flow_logs   = true

  tags = {
    Environment = "nonprod-shared"
    ManagedBy   = "terraform"
    Tenant      = "Marketing"
  }
}

output "vpc_id" {
  value = module.vpc.vpc_id
}
