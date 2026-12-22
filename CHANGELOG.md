# Changelog

All notable changes to this project will be documented in this file.

## 1.0.0 (2026-12-22)

### ⚠ BREAKING CHANGES

* public_subnets and private_subnets are now maps of
{ cidr_block, availability_zone } keyed by name, and the azs variable is
removed.

Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>

### Features

* initial vpc module ([a5233de](https://github.com/ptanthang/terraform-aws-vpc/commit/a5233deb968ce7db5d1742574aed3a435ff4cedc))
* key subnets by name and add per-az nat, s3 endpoint and flow logs ([be8b6e0](https://github.com/ptanthang/terraform-aws-vpc/commit/be8b6e01621347e75cc7ec7027c7278fd2815d20))
