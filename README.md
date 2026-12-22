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

  name       = "dev"
  cidr_block = "10.0.0.0/16"

  public_subnets = {
    a = { cidr_block = "10.0.0.0/24", availability_zone = "us-east-1a" }
    b = { cidr_block = "10.0.1.0/24", availability_zone = "us-east-1b" }
  }
  private_subnets = {
    a = { cidr_block = "10.0.10.0/24", availability_zone = "us-east-1a" }
    b = { cidr_block = "10.0.11.0/24", availability_zone = "us-east-1b" }
  }

  enable_nat_gateway = true
  single_nat_gateway = true # false = one NAT per AZ (HA)
}
```

See `examples/complete`.

### Subnet keys

The map keys (`a`, `b`) identify each subnet in the Terraform state and in its `Name` tag. You can add or remove a subnet without affecting the others, but renaming a key replaces that subnet.

### NAT gateways

- `single_nat_gateway = true` creates one NAT gateway in the first AZ that has both public and private subnets.
- `single_nat_gateway = false` creates one in each AZ that has private subnets. Each of those AZs also needs a public subnet.
- An AZ's NAT gateway sits in its first public subnet by key. Adding a public subnet whose key sorts earlier in that AZ replaces the NAT gateway and changes its public IP.

### Default security group

The module removes all rules from the VPC's default security group. Set `manage_default_security_group = false` to leave it alone.

## Inputs

| Name | Type | Default | Description |
|------|------|---------|-------------|
| name | string | - | Name prefix for all resources |
| cidr_block | string | `10.0.0.0/16` | VPC CIDR |
| public_subnets | map(object({ cidr_block, availability_zone })) | `{}` | Public subnets by key |
| private_subnets | map(object({ cidr_block, availability_zone })) | `{}` | Private subnets by key |
| enable_dns_support | bool | `true` | DNS support |
| enable_dns_hostnames | bool | `true` | DNS hostnames |
| map_public_ip_on_launch | bool | `false` | Auto public IP in public subnets |
| enable_nat_gateway | bool | `false` | Create NAT gateway(s) |
| single_nat_gateway | bool | `true` | One shared NAT vs one per AZ |
| manage_default_security_group | bool | `true` | Remove all rules from the default security group |
| enable_s3_endpoint | bool | `false` | Create an S3 gateway endpoint |
| enable_flow_logs | bool | `false` | Send flow logs to CloudWatch (charges apply) |
| flow_logs_retention_days | number | `30` | Flow log retention |
| tags | map(string) | `{}` | Tags for all resources |
| public_subnet_tags | map(string) | `{}` | Extra public subnet tags |
| private_subnet_tags | map(string) | `{}` | Extra private subnet tags |

## Outputs

| Name | Description |
|------|-------------|
| vpc_id | VPC ID |
| vpc_arn | VPC ARN |
| vpc_cidr_block | VPC CIDR |
| public_subnet_ids | Public subnet IDs, ordered by key |
| public_subnet_ids_by_key | Public subnet IDs by key |
| private_subnet_ids | Private subnet IDs, ordered by key |
| private_subnet_ids_by_key | Private subnet IDs by key |
| public_route_table_ids | Public route table IDs |
| private_route_table_ids | Private route table IDs |
| internet_gateway_id | IGW ID or null |
| nat_gateway_ids | NAT gateway IDs |
| nat_public_ips | NAT public IPs |
| default_security_group_id | Default security group ID |
| s3_endpoint_id | S3 endpoint ID or null |
| flow_logs_log_group_name | Flow logs log group or null |

## Tests

`terraform init && terraform test` runs against a mocked AWS provider, so it needs no credentials.
