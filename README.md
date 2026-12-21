# terraform-aws-vpc

Terraform module for an AWS VPC with public/private subnets across AZs, internet gateway, and optional NAT gateway(s).

## Contents

- [Usage](#usage)
- [Inputs](#inputs)
- [Outputs](#outputs)

## Usage

```hcl
module "vpc" {
  source = "path/to/terraform-aws-vpc"

  name            = "dev"
  cidr_block      = "10.0.0.0/16"
  azs             = ["us-east-1a", "us-east-1b"]
  public_subnets  = ["10.0.0.0/24", "10.0.1.0/24"]
  private_subnets = ["10.0.10.0/24", "10.0.11.0/24"]

  enable_nat_gateway = true
  single_nat_gateway = true # false = one NAT per AZ (HA)
}
```

See `examples/complete`.

## Inputs

| Name | Type | Default | Description |
|------|------|---------|-------------|
| name | string | - | Name prefix for all resources |
| cidr_block | string | `10.0.0.0/16` | VPC CIDR |
| azs | list(string) | - | AZs for subnets |
| public_subnets | list(string) | `[]` | Public subnet CIDRs |
| private_subnets | list(string) | `[]` | Private subnet CIDRs |
| enable_dns_support | bool | `true` | DNS support |
| enable_dns_hostnames | bool | `true` | DNS hostnames |
| map_public_ip_on_launch | bool | `false` | Auto public IP in public subnets |
| enable_nat_gateway | bool | `false` | Create NAT gateway(s) |
| single_nat_gateway | bool | `true` | One shared NAT vs one per AZ |
| tags | map(string) | `{}` | Tags for all resources |
| public_subnet_tags | map(string) | `{}` | Extra public subnet tags |
| private_subnet_tags | map(string) | `{}` | Extra private subnet tags |

## Outputs

| Name | Description |
|------|-------------|
| vpc_id | VPC ID |
| vpc_arn | VPC ARN |
| vpc_cidr_block | VPC CIDR |
| public_subnet_ids | Public subnet IDs |
| private_subnet_ids | Private subnet IDs |
| public_route_table_ids | Public route table IDs |
| private_route_table_ids | Private route table IDs |
| internet_gateway_id | IGW ID or null |
| nat_gateway_ids | NAT gateway IDs |
| nat_public_ips | NAT public IPs |
