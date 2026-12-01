variable "github_token" {
  description = "GitHub token with read-only access for ArgoCD"
  type        = string
  sensitive   = true
}