resource "helm_release" "argocd" {
  name             = "argocd"
  repository       = "https://argoproj.github.io/argo-helm"
  chart            = "argo-cd"
  version          = "10.20.0"
  namespace        = "argocd"
  create_namespace = true

  set = [
    {
      name  = "configs.repositories.pipemedic.name"
      value = "pipemedic"
    },
    {
      name  = "configs.repositories.pipemedic.url"
      value = "https://github.com/Shaimae118/PipeMedic"
    },
    {
      name  = "configs.repositories.pipemedic.username"
      value = "Shaimae118"
    },
  ]
  set_sensitive = [
    {
      name  = "configs.repositories.pipemedic.password"
      value = var.github_token
    }
  ]
}
