# ------------------------------------------------------------------
# pod_identity.tf: link each Kubernetes service account to ONE IAM role
#
#   namespace/service account      →   IAM role
#   ─────────────────────────────────────────────────────
#   wordpress/wordpress-sa          →   csi-demo-wordpress-role
#   db/mysql-sa                     →   csi-demo-mysql-role
#
# Any pod running as wordpress-sa gets the wordpress-role's permissions.
# Pods using any OTHER service account (even "default") get nothing.
# ------------------------------------------------------------------
resource "aws_eks_pod_identity_association" "wordpress" {
  cluster_name    = module.eks.cluster_name
  namespace       = "wordpress"
  service_account = "wordpress-sa"
  role_arn        = aws_iam_role.wordpress.arn
}

resource "aws_eks_pod_identity_association" "mysql" {
  cluster_name    = module.eks.cluster_name
  namespace       = "db"
  service_account = "mysql-sa"
  role_arn        = aws_iam_role.mysql.arn
}
