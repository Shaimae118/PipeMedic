locals {
  repo_url = "https://github.com/Shaimae118/PipeMedic"
}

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
      value = local.repo_url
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


resource "helm_release" "argocd_app" {
  name       = "argocd-app"
  repository = "https://argoproj.github.io/argo-helm"
  chart      = "argocd-apps"
  version    = "2.0.10"
  namespace  = "argocd"
  depends_on = [helm_release.argocd]
  values = [
    yamlencode({
      applications = { root = {
        namespace = "argocd"
        project   = "default"
        source = {
          repoURL        = local.repo_url
          targetRevision = "main"
          path           = "gitops/apps"
        }
        destination = {
          server = "https://kubernetes.default.svc"
        namespace = "argocd" }
        syncPolicy = {
          automated = {
            prune = true
        selfHeal = true } }
        }
      }
    })
  ]
}