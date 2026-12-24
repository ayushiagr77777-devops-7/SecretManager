# ------------------------------------------------------------------
# storageclass.tf: the "disk recipe" for MySQL and WordPress (Levels 6-7)
#
# When a pod asks for a disk, Kubernetes uses this recipe and the
# EBS CSI driver (from Level 3) creates a matching AWS disk.
# ------------------------------------------------------------------
resource "kubernetes_storage_class_v1" "gp3_encrypted" {
  metadata {
    name = "gp3-encrypted"
    annotations = {
      # Use this recipe when a pod doesn't name one
      "storageclass.kubernetes.io/is-default-class" = "true"
    }
  }

  storage_provisioner = "ebs.csi.aws.com" # the EBS CSI driver add-on

  parameters = {
    type      = "gp3"  # current-generation SSD (cheaper and faster than gp2)
    encrypted = "true" # 🔒 every disk is encrypted
  }

  reclaim_policy         = "Delete"               # delete the AWS disk when its claim is deleted (no forgotten disks costing money)
  volume_binding_mode    = "WaitForFirstConsumer" # create the disk in the SAME zone as the pod that uses it
  allow_volume_expansion = true                   # disks can be made bigger later
}
