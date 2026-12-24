# ------------------------------------------------------------------
# eks.tf: the Kubernetes cluster (Amazon EKS)
#
# What gets created:
#   • the EKS control plane (the "brain", run by AWS)
#   • 2 worker machines (t3.medium) in the PRIVATE subnets
#   • add-ons: networking, DNS, Pod Identity Agent, EBS disk driver
# ⏳ Takes about 15-20 minutes to create.
# ------------------------------------------------------------------
module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "21.31.0" # exact version: everyone who runs this gets the same code
  # checkov:skip=CKV_TF_1: Official Terraform Registry module pinned to an exact version; commit hashes apply to git sources

  name               = var.project
  kubernetes_version = var.kubernetes_version

  # --- Network: put everything in the private subnets ---
  vpc_id                   = module.vpc.vpc_id
  subnet_ids               = module.vpc.private_subnets
  control_plane_subnet_ids = module.vpc.private_subnets

  # --- Who can reach the cluster's API (where kubectl sends commands) ---
  endpoint_private_access      = true                  # nodes talk to it privately inside the VPC
  endpoint_public_access       = true                  # so YOU can use kubectl from your laptop...
  endpoint_public_access_cidrs = var.api_allowed_cidrs # ...but ONLY from your IP address

  # --- Who is admin inside Kubernetes ---
  # Uses "Access Entries" (modern way). The IAM user who runs terraform apply
  # (csi-demo-admin) becomes cluster admin automatically.
  authentication_mode                      = "API"
  enable_cluster_creator_admin_permissions = true

  # --- Logging: control plane logs go to CloudWatch ---
  # "audit" = a record of every action anyone takes in the cluster
  enabled_log_types                      = ["api", "audit", "authenticator"]
  cloudwatch_log_group_retention_in_days = 7 # keep 7 days (cheaper than the default 90)

  # --- Encryption of Kubernetes' own data ---
  # EKS already encrypts all Kubernetes data with an AWS-owned key by default.
  # A custom KMS key is outside this project's scope, so we turn the module's off.
  create_kms_key    = false
  encryption_config = null

  # We use EKS Pod Identity, not the older IRSA method, so no OIDC provider is needed
  enable_irsa = false

  # --- Add-ons (extra components AWS installs and updates for us) ---
  addons = {
    vpc-cni = {
      before_compute = true # networking must exist before nodes start
    }
    eks-pod-identity-agent = {
      before_compute = true # hands IAM roles to pods (used by our CSI driver setup)
    }
    kube-proxy = {}
    coredns    = {} # DNS inside the cluster (e.g. "mysql.db.svc.cluster.local")
    aws-ebs-csi-driver = {
      # Creates EBS disks for MySQL/WordPress, using the role from iam.tf
      pod_identity_association = [{
        role_arn        = aws_iam_role.ebs_csi.arn
        service_account = "ebs-csi-controller-sa"
      }]
    }
  }

  # --- Worker machines ---
  eks_managed_node_groups = {
    default = {
      ami_type       = "AL2023_x86_64_STANDARD" # Amazon Linux 2023
      instance_types = [var.node_instance_type]

      min_size     = 2
      max_size     = 3
      desired_size = 2

      # Security: the module's defaults already require IMDSv2 with hop limit 1,
      # which stops pods from stealing the NODE's AWS permissions.
      # We write it out here so it's visible:
      metadata_options = {
        http_endpoint               = "enabled"
        http_tokens                 = "required"
        http_put_response_hop_limit = 1
      }

      # Encrypted 20 GB system disk for each node
      block_device_mappings = {
        root = {
          device_name = "/dev/xvda"
          ebs = {
            volume_size           = 20
            volume_type           = "gp3"
            encrypted             = true
            delete_on_termination = true
          }
        }
      }
    }
  }
}
