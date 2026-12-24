# ------------------------------------------------------------------
# helm.tf: install the Secrets Store CSI Driver + the AWS provider
#
#   ┌───────────────────────────────┐      ┌──────────────────────────┐
#   │ secrets-store-csi-driver      │ ───▶ │ AWS provider (ASCP)      │ ───▶ AWS Secrets Manager
#   │ "the delivery person":        │      │ "knows how to talk to    │
#   │ mounts secret files into pods │      │  AWS" + uses Pod Identity│
#   └───────────────────────────────┘      └──────────────────────────┘
#
# Both run on EVERY node (DaemonSets) in the kube-system namespace.
# ------------------------------------------------------------------

# 1) The CSI driver itself (from the Kubernetes project)
resource "helm_release" "secrets_store_csi_driver" {
  name       = "secrets-store-csi-driver"
  repository = "https://kubernetes-sigs.github.io/secrets-store-csi-driver/charts"
  chart      = "secrets-store-csi-driver"
  version    = "1.6.2" # exact version, so every install is identical
  namespace  = "kube-system"

  values = [yamlencode({
    # 🔐 NEVER copy secrets into Kubernetes Secret objects.
    # Secrets exist only as in-memory files inside the pods that need them.
    syncSecret = {
      enabled = false
    }

    # 🔄 Check Secrets Manager regularly and update the files in running pods
    # when a secret changes (this powers the zero-downtime rotation in Level 8)
    enableSecretRotation = true
    rotationPollInterval = var.rotation_poll_interval

    # 🪪 VERY IMPORTANT for Pod Identity:
    # When a pod mounts a secret, the driver asks Kubernetes for a short-lived
    # token proving "I am service account X". The AWS provider swaps that token
    # for temporary AWS credentials of the role linked to X.
    # Only the Pod Identity audience is listed (we don't use the older IRSA method).
    tokenRequests = [
      { audience = "pods.eks.amazonaws.com" }
    ]
  })]
}

# 2) The AWS provider for the driver (from AWS), also called "ASCP"
resource "helm_release" "secrets_provider_aws" {
  name       = "secrets-provider-aws"
  repository = "https://aws.github.io/secrets-store-csi-driver-provider-aws"
  chart      = "secrets-store-csi-driver-provider-aws"
  version    = "4.0.0"
  namespace  = "kube-system"

  values = [yamlencode({
    # This chart can ALSO install the CSI driver. We already installed it
    # above (with our own security settings), so switch the built-in copy off
    # to avoid two drivers fighting each other.
    "secrets-store-csi-driver" = {
      install = false
    }

    # Tell the provider our region directly. Two benefits:
    #  • it doesn't need the node's metadata service (blocked in Level 3)
    #  • the chart skips giving it permission to read node info (less privilege)
    awsRegion = var.region
  })]

  # Install the driver first, then the provider
  depends_on = [helm_release.secrets_store_csi_driver]
}
