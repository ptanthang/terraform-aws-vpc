variable "name" {
  description = "Name prefix for all resources"
  type        = string
}

variable "cidr_block" {
  description = "IPv4 CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnets" {
  description = "Public subnets, keyed by a stable name that you choose (used in resource addresses and Name tags)"
  type = map(object({
    cidr_block        = string
    availability_zone = string
  }))
  default = {}
}

variable "private_subnets" {
  description = "Private subnets, keyed by a stable name that you choose (used in resource addresses and Name tags)"
  type = map(object({
    cidr_block        = string
    availability_zone = string
  }))
  default = {}
}

variable "enable_dns_support" {
  description = "Enable DNS support in the VPC"
  type        = bool
  default     = true
}

variable "enable_dns_hostnames" {
  description = "Enable DNS hostnames in the VPC"
  type        = bool
  default     = true
}

variable "map_public_ip_on_launch" {
  description = "Auto-assign public IPs to instances in public subnets"
  type        = bool
  default     = false
}

variable "enable_nat_gateway" {
  description = "Create NAT gateway(s) for private subnet egress. Needs at least one public and one private subnet"
  type        = bool
  default     = false

  validation {
    condition     = !var.enable_nat_gateway || (length(var.public_subnets) > 0 && length(var.private_subnets) > 0)
    error_message = "enable_nat_gateway needs at least one public subnet (to host the NAT gateway) and one private subnet (to use it)."
  }
}

variable "single_nat_gateway" {
  description = "Use one shared NAT gateway instead of one per AZ that has private subnets (cheaper, not HA)"
  type        = bool
  default     = true

  validation {
    condition = !var.enable_nat_gateway || var.single_nat_gateway || length(setsubtract(
      [for s in values(var.private_subnets) : s.availability_zone],
      [for s in values(var.public_subnets) : s.availability_zone]
    )) == 0
    error_message = "With single_nat_gateway = false, every AZ that has a private subnet also needs a public subnet to host its NAT gateway."
  }
}

variable "manage_default_security_group" {
  description = "Remove all rules from the VPC's default security group, so nothing can rely on it by accident"
  type        = bool
  default     = true
}

variable "enable_s3_endpoint" {
  description = "Create an S3 gateway endpoint (no hourly charge) on all of the module's route tables"
  type        = bool
  default     = false
}

variable "enable_flow_logs" {
  description = "Send VPC flow logs to a CloudWatch log group (CloudWatch charges apply)"
  type        = bool
  default     = false
}

variable "flow_logs_retention_days" {
  description = "Days to keep flow logs in CloudWatch"
  type        = number
  default     = 30
}

variable "tags" {
  description = "Tags applied to all resources"
  type        = map(string)
  default     = {}
}

variable "public_subnet_tags" {
  description = "Extra tags for public subnets"
  type        = map(string)
  default     = {}
}

variable "private_subnet_tags" {
  description = "Extra tags for private subnets"
  type        = map(string)
  default     = {}
}
