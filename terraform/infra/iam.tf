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

# (Level 5 will add wordpress-role here, and Level 6 mysql-role.)
