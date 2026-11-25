provider "kind" {}
resource "kind_cluster" "pipemedic" {
    name = "pipemedic"
    wait_for_ready = true
    kind_config = <<KIONF
kind: Cluster
nodes:
- role: control-plane
- role: worker
- role: worker
KIONF
}