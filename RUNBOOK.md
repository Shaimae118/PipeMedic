# PipeMedic — Runbook
 
How to start, check, rebuild and troubleshoot the PipeMedic platform.
Run every command from the repo root (`~/projects/PipeMedic`) unless stated otherwise.
 
---
 
## 1. Prerequisites
 
| Tool | Check it's installed |
|---|---|
| Docker | `docker --version` |
| kind | `kind --version` |
| kubectl | `kubectl version --client` |
| Terraform | `terraform version` |
| jq | `jq --version` |
 
---
 
## 2. Start a work session (every time you come back)
 
1. **Docker is running** — the cluster nodes are Docker containers.
   ```bash
   docker ps          # expect 3 containers: pipemedic-control-plane, pipemedic-worker, pipemedic-worker2
   # if empty:
   sudo systemctl start docker
   ```
 
2. **The cluster is alive**
   ```bash
   kubectl config current-context   # expect: kind-pipemedic
   kubectl get nodes                # expect: 3 nodes, all Ready
   ```
   If the cluster doesn't exist → go to section 3.
 
3. **ArgoCD is running**
   ```bash
   kubectl get pods -n argocd       # expect: all Running
   ```
 
4. **Open the ArgoCD UI** — in a separate terminal, and leave it open (closing it closes the tunnel):
   ```bash
   kubectl port-forward svc/argocd-server -n argocd 8080:443
   ```
   Then open https://localhost:8080 (accept the self-signed certificate warning).
   - Username: `admin`
   - Password:
     ```bash
     kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d
     ```
 
---
 
## 3. Rebuild the platform from scratch
 
Everything is rebuilt from Git and Terraform.
 
```bash
cd infra/terraform
 
# Give Terraform the GitHub token (read-only, PipeMedic repo only).
# Paste the token after the first command, then press Enter — nothing is displayed.
read -s TF_VAR_github_token
export TF_VAR_github_token
echo ${#TF_VAR_github_token}   # should print a number (~90), not 0
 
terraform init                 # only needed the first time, or after changing providers
terraform plan
terraform apply
```
 
Terraform creates: the kind cluster → ArgoCD → the repo connection → the `root` app.
ArgoCD then deploys everything in `gitops/apps/` on its own.
 
To delete everything:
```bash
terraform destroy
```
 
> The token variable only lasts for the current terminal. Set it again in a new terminal.
 
---
 
## 4. Deploy something new (GitOps)
 
1. Add or change a file in `gitops/apps/` (or in a folder an app points to).
2. Save, commit, push to `main`.
3. ArgoCD picks it up within ~3 minutes. To force it: open `root` in the UI → **Refresh**.
 
Never install with `kubectl apply` or `helm install` by hand: ArgoCD would undo it (self-heal).
 
---
 
## 5. Check each component
 
### CNPG operator (manages Postgres)
```bash
kubectl get pods -n cnpg-system          # expect: 1 operator pod, Running
kubectl get crd | grep cnpg              # expect: clusters.postgresql.cnpg.io among others
```
 
### Warehouse database
```bash
kubectl get cluster -n data              # expect: STATUS "Cluster in healthy state", READY 1
kubectl get pods -n data                 # expect: warehouse-1, 1/1 Running
kubectl get svc -n data                  # warehouse-rw = the address Airflow and dbt use
kubectl get secret -n data warehouse-app # credentials for the pipemedic user
```
 
Open a SQL session on the warehouse:
```bash
kubectl exec -it -n data warehouse-1 -- psql -d warehouse
```
Useful `psql` commands: `\l` (databases), `\dn` (schemas), `\dt raw.*` (tables in a schema), `\q` (quit).
 
---
 
## 6. Troubleshooting
 
| Symptom | Likely cause | Fix |
|---|---|---|
| Browser: "127.0.0.1 refused to connect" | The port-forward tunnel is closed | Rerun the `kubectl port-forward` command (section 2, step 4) |
| `kubectl`: "connection refused" | Docker stopped, or the cluster was deleted | Start Docker; if still failing, rebuild (section 3) |
| New file pushed, nothing in ArgoCD | Pushed to the wrong branch, or ArgoCD hasn't refreshed | Check the file is on GitHub on `main`; click Refresh on `root` |
| App stuck "OutOfSync" or red | Error in the YAML, or a missing dependency | Open the app in ArgoCD → read the error in Sync Status / Events |
| Pod `Running` but `0/1` ready | Still starting (readiness check not passed yet) | Wait 1–2 minutes; if it lasts, `kubectl describe pod <name> -n <namespace>` |
| Terraform asks for `github_token` | `TF_VAR_github_token` not set in this terminal | Set it (section 3) |
 
---
 
## 7. Never commit
 
- `*.tfstate`, `*.tfstate.backup` — contain certificates and the GitHub token in plain text
- `.terraform/` — downloaded provider binaries
- Any token, password or key
 