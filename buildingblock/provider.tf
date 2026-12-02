provider "stackit" {
  default_region = "eu01"
  experiments    = ["ske"]
}

ephemeral "stackit_ske_kubeconfig" "this" {
  project_id   = local.ske_project_id
  cluster_name = local.ske_cluster_name
}

locals {
  kubeconfig = yamldecode(ephemeral.stackit_ske_kubeconfig.this.kube_config)
}

provider "kubernetes" {
  host                   = local.kubeconfig.clusters[0].cluster.server
  cluster_ca_certificate = base64decode(local.kubeconfig.clusters[0].cluster["certificate-authority-data"])
  client_certificate     = base64decode(local.kubeconfig.users[0].user["client-certificate-data"])
  client_key             = base64decode(local.kubeconfig.users[0].user["client-key-data"])
}
