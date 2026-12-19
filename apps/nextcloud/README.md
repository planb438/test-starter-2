# Nextcloud stack
Files, calendar and contacts for a small team. Nextcloud 30 + PostgreSQL 16, private database network, TLS from the lab CA.

1. `bash scripts/seal-stack.sh nextcloud prod` (random DB + admin passwords, sealed; the script prints the admin login once)
2. Commit and push. Argo CD creates `nextcloud-prod`.
3. Add `cloud.lab.local` to `/etc/hosts` and open https://cloud.lab.local. First start takes 1-2 minutes.

RAM: about 1-1.5 GB with the database. Change `cloud.lab.local` in `base/app.yaml` (2 places) and the Ingress for a real domain.
