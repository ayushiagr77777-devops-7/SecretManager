# ------------------------------------------------------------------
# namespaces.tf: separate "rooms" for the database and the website
#
# Keeping MySQL and WordPress in different namespaces means each one
# has its own service account, and therefore its own AWS permissions.
#
# Pod Security labels: Kubernetes' built-in safety rules for pods.
#   enforce = baseline   → BLOCKS clearly dangerous pods (privileged, host access)
#   warn    = restricted → only WARNS about the strictest rules (the official
#                          MySQL/WordPress images can't meet all of them)
# ------------------------------------------------------------------
locals {
  pod_security_labels = {
    "pod-security.kubernetes.io/enforce" = "baseline"
    "pod-security.kubernetes.io/warn"    = "restricted"
    "pod-security.kubernetes.io/audit"   = "restricted"
  }
}

resource "kubernetes_namespace_v1" "db" {
  metadata {
    name   = "db"
    labels = local.pod_security_labels
  }
}

resource "kubernetes_namespace_v1" "wordpress" {
  metadata {
    name   = "wordpress"
    labels = local.pod_security_labels
  }
}
