output "vpc_id" {
  description = "VPC ID"
  value       = aws_vpc.this.id
}

output "vpc_arn" {
  description = "VPC ARN"
  value       = aws_vpc.this.arn
}

output "vpc_cidr_block" {
  description = "VPC CIDR block"
  value       = aws_vpc.this.cidr_block
}

output "public_subnet_ids" {
  description = "Public subnet IDs, ordered by subnet key"
  value       = values(aws_subnet.public)[*].id
}

output "public_subnet_ids_by_key" {
  description = "Public subnet IDs by subnet key"
  value       = { for key, subnet in aws_subnet.public : key => subnet.id }
}

output "private_subnet_ids" {
  description = "Private subnet IDs, ordered by subnet key"
  value       = values(aws_subnet.private)[*].id
}

output "private_subnet_ids_by_key" {
  description = "Private subnet IDs by subnet key"
  value       = { for key, subnet in aws_subnet.private : key => subnet.id }
}

output "public_route_table_ids" {
  description = "Public route table IDs"
  value       = aws_route_table.public[*].id
}

output "private_route_table_ids" {
  description = "Private route table IDs, ordered by subnet key"
  value       = values(aws_route_table.private)[*].id
}

output "internet_gateway_id" {
  description = "Internet gateway ID (null if no public subnets)"
  value       = try(aws_internet_gateway.this[0].id, null)
}

output "nat_gateway_ids" {
  description = "NAT gateway IDs, ordered by AZ"
  value       = values(aws_nat_gateway.this)[*].id
}

output "nat_public_ips" {
  description = "NAT gateway public IPs, ordered by AZ"
  value       = values(aws_eip.nat)[*].public_ip
}

output "default_security_group_id" {
  description = "ID of the VPC's default security group"
  value       = aws_vpc.this.default_security_group_id
}

output "s3_endpoint_id" {
  description = "S3 gateway endpoint ID (null if disabled)"
  value       = try(aws_vpc_endpoint.s3[0].id, null)
}

output "flow_logs_log_group_name" {
  description = "CloudWatch log group for flow logs (null if disabled)"
  value       = try(aws_cloudwatch_log_group.flow_logs[0].name, null)
}
