# Runs against a mocked provider: no AWS account or credentials needed.
mock_provider "aws" {
  mock_resource "aws_iam_role" {
    defaults = {
      arn = "arn:aws:iam::123456789012:role/mock"
    }
  }
  mock_resource "aws_cloudwatch_log_group" {
    defaults = {
      arn = "arn:aws:logs:us-east-1:123456789012:log-group:mock"
    }
  }
}

variables {
  name = "test"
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
}

run "defaults" {
  command = plan

  assert {
    condition     = length(aws_nat_gateway.this) == 0 && length(aws_route.private_nat) == 0
    error_message = "NAT must be off by default."
  }
  assert {
    condition     = length(aws_default_security_group.this) == 1
    error_message = "The default security group must be locked down by default."
  }
  assert {
    condition     = length(aws_vpc_endpoint.s3) == 0 && length(aws_flow_log.this) == 0
    error_message = "The S3 endpoint and flow logs must be off by default."
  }
}

run "vpc_only" {
  command = plan
  variables {
    public_subnets  = {}
    private_subnets = {}
  }

  assert {
    condition     = length(aws_internet_gateway.this) == 0 && output.internet_gateway_id == null
    error_message = "No public subnets must mean no internet gateway."
  }
}

run "private_only" {
  command = plan
  variables {
    public_subnets = {}
  }

  assert {
    condition     = length(aws_subnet.private) == 3 && length(aws_internet_gateway.this) == 0
    error_message = "Private subnets must work without public subnets."
  }
}

run "single_nat" {
  command = apply
  variables {
    enable_nat_gateway = true
  }

  assert {
    condition     = keys(aws_nat_gateway.this) == ["us-east-1a"]
    error_message = "Expected one shared NAT gateway in the first AZ."
  }
  assert {
    condition     = alltrue([for r in aws_route.private_nat : r.nat_gateway_id == aws_nat_gateway.this["us-east-1a"].id]) && length(aws_route.private_nat) == 3
    error_message = "Every private subnet must route through the shared NAT gateway."
  }
}

run "single_nat_without_shared_az" {
  command = plan
  variables {
    public_subnets     = { d = { cidr_block = "10.0.3.0/24", availability_zone = "us-east-1d" } }
    enable_nat_gateway = true
  }

  assert {
    condition     = keys(aws_nat_gateway.this) == ["us-east-1d"]
    error_message = "The shared NAT gateway must fall back to a public AZ."
  }
}

# Same state as single_nat, minus the middle subnet: the others must keep their IDs.
run "removing_middle_subnet_keeps_others" {
  command = apply
  variables {
    enable_nat_gateway = true
    private_subnets = {
      a = { cidr_block = "10.0.10.0/24", availability_zone = "us-east-1a" }
      c = { cidr_block = "10.0.12.0/24", availability_zone = "us-east-1c" }
    }
  }

  assert {
    condition = alltrue([
      for key in ["a", "c"] : output.private_subnet_ids_by_key[key] == run.single_nat.private_subnet_ids_by_key[key]
    ])
    error_message = "Removing one subnet must not replace the others."
  }
}

run "nat_per_az_with_extra_public_subnets" {
  command = apply
  variables {
    public_subnets = {
      a  = { cidr_block = "10.0.0.0/24", availability_zone = "us-east-1a" }
      b  = { cidr_block = "10.0.1.0/24", availability_zone = "us-east-1b" }
      c  = { cidr_block = "10.0.2.0/24", availability_zone = "us-east-1c" }
      a2 = { cidr_block = "10.0.3.0/24", availability_zone = "us-east-1a" }
      b2 = { cidr_block = "10.0.4.0/24", availability_zone = "us-east-1b" }
      c2 = { cidr_block = "10.0.5.0/24", availability_zone = "us-east-1c" }
    }
    enable_nat_gateway = true
    single_nat_gateway = false
  }

  assert {
    condition     = length(aws_nat_gateway.this) == 3
    error_message = "Expected one NAT gateway per AZ, not one per public subnet."
  }
  assert {
    condition = alltrue([
      for key, subnet in var.private_subnets :
      aws_route.private_nat[key].nat_gateway_id == aws_nat_gateway.this[subnet.availability_zone].id
    ])
    error_message = "Each private subnet must use the NAT gateway in its own AZ."
  }
}

run "optional_features" {
  command = apply
  variables {
    enable_s3_endpoint            = true
    enable_flow_logs              = true
    manage_default_security_group = false
  }

  assert {
    condition     = length(aws_vpc_endpoint.s3[0].route_table_ids) == 4
    error_message = "The S3 endpoint must cover the public and all private route tables."
  }
  assert {
    condition     = length(aws_flow_log.this) == 1 && length(aws_default_security_group.this) == 0
    error_message = "Feature switches must be honoured."
  }
}

run "rejects_nat_without_public_subnets" {
  command = plan
  variables {
    public_subnets     = {}
    enable_nat_gateway = true
  }
  expect_failures = [var.enable_nat_gateway]
}

run "rejects_nat_per_az_with_uncovered_az" {
  command = plan
  variables {
    public_subnets     = { a = { cidr_block = "10.0.0.0/24", availability_zone = "us-east-1a" } }
    enable_nat_gateway = true
    single_nat_gateway = false
  }
  expect_failures = [var.single_nat_gateway]
}
