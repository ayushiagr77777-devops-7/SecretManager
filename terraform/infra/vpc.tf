# ------------------------------------------------------------------
# vpc.tf: the private network for our cluster
#
#   Internet
#      │
#   [Public subnets]   ← only the NAT gateway lives here
#      │ (NAT = lets private machines reach the internet one way,
#      │  e.g. to download container images; nobody can come IN)
#   [Private subnets]  ← our worker nodes + pods live here (no public IPs)
#
# We use the official ready-made VPC module, so this is short.
# ------------------------------------------------------------------

# Availability zones = separate data centers in the region.
# We name EXACTLY which 2 zones to use (e.g. us-east-1a and us-east-1b),
# so the network never changes by surprise if AWS adds a new zone.
# Using 2 zones means one data center failing doesn't stop us.
data "aws_availability_zones" "selected" {
  state = "available"

  filter {
    name   = "zone-name"
    values = ["${var.region}a", "${var.region}b"]
  }
}

locals {
  azs = data.aws_availability_zones.selected.names
}

module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "6.9.0" # exact version: everyone who runs this gets the same code
  # checkov:skip=CKV_TF_1: Official Terraform Registry module pinned to an exact version; commit hashes apply to git sources

  name = var.project
  cidr = "10.0.0.0/16" # the address range of our private network (65,536 addresses)
  azs  = local.azs

  # Big private subnets: on EKS every pod gets its own IP address
  private_subnets = ["10.0.0.0/20", "10.0.16.0/20"]  # 4,096 addresses each
  public_subnets  = ["10.0.48.0/24", "10.0.49.0/24"] # small: only the NAT lives here

  # One NAT gateway (not one per zone) to keep the cost down for a demo
  enable_nat_gateway = true
  single_nat_gateway = true

  enable_dns_hostnames = true
  enable_dns_support   = true

  # Tags that tell Kubernetes which subnets to use for load balancers (future use)
  public_subnet_tags = {
    "kubernetes.io/role/elb" = 1
  }
  private_subnet_tags = {
    "kubernetes.io/role/internal-elb" = 1
  }
}
