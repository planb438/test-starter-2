# Setup: from zero to a running, hardened lab

**You need:** an Ubuntu 22.04/24.04 machine with 16 GB+ RAM and 4+ CPU cores (or an AWS or Google Cloud account),
a GitHub account, and about 1 hour.

## 1. Put the kit in YOUR private Git repo (Argo CD deploys from Git)
```bash
unzip cloudkanata-lab-kit-*.zip && cd cloudkanata-lab-kit
git init -b main && git add -A && git commit -m "CloudKanata lab kit"
# create an EMPTY private repo on GitHub, then:
git remote add origin https://github.com/<you>/<repo>.git && git push -u origin main
cp config.env.example config.env && nano config.env     # your repo URL (+ domain / GCP project if used)
bash scripts/configure.sh && git add -A && git commit -m configure && git push
```
**`git push` asks for a password?** GitHub wants a token, not your password: Settings → Developer settings →
Personal access tokens → tick **repo** and **workflow** (the kit includes a GitHub Actions file, and pushes are
refused without `workflow`). Or use SSH.

Private repo? Give Argo CD read access once it is installed (step 4): Settings → Repositories → Connect repo
(a read-only deploy key or a fine-grained token).

## 2. VMs
The VMs are named `ck-cp1`, `ck-w1`, `ck-w2` (192.168.122.20–22), so they never touch other VMs on your machine.
Already running another Kubernetes lab on the same host? Stop it first: both together need ~22 GB RAM,
and both may use MetalLB on 192.168.122.240–250.
```bash
bash scripts/host-prep.sh             # KVM, libvirt, Terraform, Ansible, SSH key. Log out and back in after.
cd infra/libvirt && terraform init && terraform apply && cd ../..
```
## 3. Kubernetes (kubeadm, hardened)
```bash
cd ansible && ansible-galaxy collection install -r requirements.yml && ansible-playbook site.yml && cd ..
export KUBECONFIG=$PWD/ansible/kubeconfig-lab && kubectl get nodes
cd ansible && ansible-playbook security.yml && cd ..      # API server audit log + encryption at rest + kube-bench
```
## 4. GitOps
```bash
bash scripts/bootstrap-argocd.sh      # installs Argo CD, applies clusters/lab/root.yaml, prints the admin password
```
Argo CD now installs the platform (Traefik, cert-manager, Kyverno, Sealed Secrets...) and the labs.
**Change the admin password, then delete the initial secret:** `kubectl -n argocd delete secret argocd-initial-admin-secret`.

## 5. App stacks (Wiki.js / Nextcloud / Odoo)
```bash
git mv clusters/lab/optional/10-workloads.yaml clusters/lab/apps/   # turns on apps/*/overlays/*
bash scripts/seal-stack.sh wikijs prod                          # repeat for nextcloud / odoo if your kit has them
git add -A && git commit -m "apps" && git push
```
Point the hostnames at Traefik once:
```bash
IP=$(kubectl -n traefik get svc traefik -o jsonpath='{.status.loadBalancer.ingress[0].ip}')
echo "$IP argocd.lab.local wiki.lab.local cloud.lab.local odoo.lab.local" | sudo tee -a /etc/hosts
```
Trust the lab CA once (labs/04-ingress-tls/README.md) so the browser shows a padlock.

## 6. Check everything
```bash
for t in labs/*/tests/test.sh; do bash $t; done     # every lab prints PASS/FAIL
```
**Standard/Advanced:** AWS → `infra/aws/README.md` (EC2 + kubeadm). Google Cloud → `infra/gcp/README.md` and `clusters/gke/README.md`. Monitoring, backups and alerts →
`clusters/lab/optional/README.md` (run the setup script it names; each one seals its own secret).

Stuck? Email cloudkanata@gmail.com with the command you ran and the error.
