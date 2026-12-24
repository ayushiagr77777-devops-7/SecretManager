# ------------------------------------------------------------------
# service_accounts.tf: the "ID cards" our pods will use
#
# Each service account will be linked to ONE IAM role (Levels 5 and 6):
#   db/mysql-sa             → mysql-role     (root + app secrets)
#   wordpress/wordpress-sa  → wordpress-role (app + keys secrets, NOT root)
#
# automount_service_account_token = false
#   → the pod does NOT get a Kubernetes API token mounted inside it.
#   MySQL and WordPress never need to talk to the Kubernetes API, so if
#   either is hacked, the attacker can't use it to control the cluster.
#   (The CSI driver still gets its own short-lived token for AWS; see helm.tf.)
# ------------------------------------------------------------------
resource "kubernetes_service_account_v1" "mysql" {
  metadata {
    name      = "mysql-sa"
    namespace = kubernetes_namespace_v1.db.metadata[0].name
  }
  automount_service_account_token = false
}

resource "kubernetes_service_account_v1" "wordpress" {
  metadata {
    name      = "wordpress-sa"
    namespace = kubernetes_namespace_v1.wordpress.metadata[0].name
  }
  automount_service_account_token = false
}
