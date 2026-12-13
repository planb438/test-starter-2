# Optional platform apps (not deployed until you enable them)

Argo CD only watches `clusters/lab/apps/`. Apps here need a secret first, so a script seals the
secret **and** copies the app into `apps/` in one step:

| App | Enable with | Needs |
|---|---|---|
| `13-monitoring.yaml` (Prometheus + Grafana) | `bash scripts/setup-monitoring.sh` | kubeseal |
| `14-velero.yaml` (nightly backups to S3) | `bash scripts/setup-velero.sh <bucket> <region>` | S3 bucket + IAM user (`docs/aws-velero.md`) |
| `10-workloads.yaml` (apps in dev/stage/prod) | see below | sealed stack passwords |

## Business apps (dev / stage / prod)
`10-workloads.yaml` deploys every `apps/<app>/overlays/<env>` (podinfo, Wiki.js, Nextcloud, Odoo).
Seal each stack's passwords first (`bash scripts/seal-stack.sh <stack> prod`), then:
`git mv clusters/lab/optional/10-workloads.yaml clusters/lab/apps/ && git commit -am "apps on" && git push`.
Don't want a stack? Delete its folder under `apps/` before you push.

Velero on the laptop needs an S3 bucket (AWS) or a GCS bucket with a sealed key file (no Workload Identity on a laptop).
