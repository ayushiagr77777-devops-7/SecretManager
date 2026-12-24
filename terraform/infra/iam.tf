# ------------------------------------------------------------------
# iam.tf: IAM roles ("permission slips") for pods
#
# How EKS Pod Identity works, in simple words:
#   1. We create an IAM role that says "EKS pods may wear me"   (trust policy)
#   2. We attach permissions to the role                       (what it can do)
#   3. We LINK the role to ONE Kubernetes service account       (pod identity association)
#   → Only pods running as that service account get the role's permissions.
# ------------------------------------------------------------------

# Trust policy shared by all our pod roles:
# "The EKS Pod Identity service is allowed to hand out this role."
data "aws_iam_policy_document" "pod_identity_trust" {
  statement {
    sid     = "AllowEksPodIdentity"
    effect  = "Allow"
    actions = ["sts:AssumeRole", "sts:TagSession"]

    principals {
      type        = "Service"
      identifiers = ["pods.eks.amazonaws.com"]
    }
  }
}

# ------------------------------------------------------------------
# Role for the EBS CSI driver (the add-on that creates disks for MySQL
# and WordPress). It needs permission to create and attach EBS volumes.
# Linked to service account kube-system/ebs-csi-controller-sa in eks.tf.
# ------------------------------------------------------------------
resource "aws_iam_role" "ebs_csi" {
  name               = "${var.project}-ebs-csi-role"
  description        = "Lets the EBS CSI driver create and attach disks for pods"
  assume_role_policy = data.aws_iam_policy_document.pod_identity_trust.json
}

resource "aws_iam_role_policy_attachment" "ebs_csi" {
  role       = aws_iam_role.ebs_csi.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonEBSCSIDriverPolicy" # AWS-managed policy made for this driver
}

# ------------------------------------------------------------------
# Role for WordPress pods (service account wordpress/wordpress-sa)
#
# LEAST PRIVILEGE: it may read ONLY the exact secrets WordPress needs,
# named by their full ARN, not "*" (all secrets) like in the video.
#   ✅ csi-demo/mysql/app        (DB username + password)
#   ❌ csi-demo/mysql/root       (admin password: never!)
#   ❌ every other secret in the account
# ------------------------------------------------------------------
resource "aws_iam_role" "wordpress" {
  name               = "${var.project}-wordpress-role"
  description        = "Lets WordPress pods read only their own secrets from Secrets Manager"
  assume_role_policy = data.aws_iam_policy_document.pod_identity_trust.json
}

data "aws_iam_policy_document" "wordpress_secrets" {
  statement {
    sid    = "ReadOnlyWordPressSecrets"
    effect = "Allow"
    actions = [
      "secretsmanager:GetSecretValue", # read the secret's value
      "secretsmanager:DescribeSecret", # read its details (name, version)
    ]
    resources = [
      aws_secretsmanager_secret.mysql_app.arn,
      # Level 7 adds the WordPress keys secret here
    ]
  }
}

resource "aws_iam_role_policy" "wordpress_secrets" {
  name   = "read-wordpress-secrets"
  role   = aws_iam_role.wordpress.id
  policy = data.aws_iam_policy_document.wordpress_secrets.json
}

# ------------------------------------------------------------------
# Role for the MySQL pod (service account db/mysql-sa)
#
# MySQL needs BOTH secrets on its first start:
#   ✅ csi-demo/mysql/root   → to set its admin password
#   ✅ csi-demo/mysql/app    → to create the "wpuser" account for WordPress
#   ❌ csi-demo/wordpress/keys (Level 7) → not MySQL's business
# ------------------------------------------------------------------
resource "aws_iam_role" "mysql" {
  name               = "${var.project}-mysql-role"
  description        = "Lets the MySQL pod read only the MySQL secrets from Secrets Manager"
  assume_role_policy = data.aws_iam_policy_document.pod_identity_trust.json
}

data "aws_iam_policy_document" "mysql_secrets" {
  statement {
    sid    = "ReadOnlyMySQLSecrets"
    effect = "Allow"
    actions = [
      "secretsmanager:GetSecretValue",
      "secretsmanager:DescribeSecret",
    ]
    resources = [
      aws_secretsmanager_secret.mysql_root.arn,
      aws_secretsmanager_secret.mysql_app.arn,
    ]
  }
}

resource "aws_iam_role_policy" "mysql_secrets" {
  name   = "read-mysql-secrets"
  role   = aws_iam_role.mysql.id
  policy = data.aws_iam_policy_document.mysql_secrets.json
}
