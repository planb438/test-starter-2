# Wiki.js stack
Team wiki for runbooks and docs. Wiki.js 2 + PostgreSQL 16, private database network, TLS from the lab CA.

1. `bash scripts/seal-stack.sh wikijs prod` (makes random passwords and seals them; nothing plain-text goes to Git)
2. Commit and push. Argo CD creates `wikijs-prod` (needs `clusters/lab/optional/10-workloads.yaml` enabled, see SETUP.md).
3. Add `wiki.lab.local` to `/etc/hosts` (Traefik IP) and open https://wiki.lab.local. Create the admin account on the first screen.

RAM: about 0.5 GB with the database.
