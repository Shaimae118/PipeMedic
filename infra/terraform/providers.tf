provider "kind" {}
provider "helm" {
  kubernetes = {
    host                   = kind_cluster.pipemedic.endpoint
    client_certificate     = kind_cluster.pipemedic.client_certificate
    client_key             = kind_cluster.pipemedic.client_key
    cluster_ca_certificate = kind_cluster.pipemedic.cluster_ca_certificate
  }
}