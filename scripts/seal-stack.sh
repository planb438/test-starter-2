#!/usr/bin/env bash
# Make random passwords for an app stack and seal them into apps/<stack>/overlays/<env>/sealedsecret.yaml.
# Usage: bash scripts/seal-stack.sh <wikijs|nextcloud|odoo> [env=prod]
# Needs: kubectl (pointed at your cluster), kubeseal, and the Sealed Secrets controller running.
set -euo pipefail
STACK="${1:?Usage: seal-stack.sh <wikijs|nextcloud|odoo> [env]}"; ENV="${2:-prod}"
REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$REPO_DIR/apps/$STACK/overlays/$ENV/sealedsecret.yaml"
command -v kubeseal >/dev/null || { echo "kubeseal missing: https://github.com/bitnami-labs/sealed-secrets/releases"; exit 1; }
rnd() { openssl rand -base64 32 | tr -dc 'A-Za-z0-9' | head -c 24; }
case "$STACK" in
  wikijs)    ARGS=(--from-literal=DB_USER=wiki --from-literal=DB_PASS="$(rnd)") ;;
  nextcloud) ADMIN_PW="$(rnd)"
             ARGS=(--from-literal=POSTGRES_USER=nextcloud --from-literal=POSTGRES_PASSWORD="$(rnd)"
                   --from-literal=ADMIN_USER=admin --from-literal=ADMIN_PASSWORD="$ADMIN_PW") ;;
  odoo)      ARGS=(--from-literal=DB_USER=odoo --from-literal=DB_PASSWORD="$(rnd)") ;;
  *) echo "Unknown stack: $STACK"; exit 1 ;;
esac
kubectl create secret generic "$STACK-secrets" -n "$ENV" "${ARGS[@]}" --dry-run=client -o yaml \
  | kubeseal --format yaml > "$OUT"
echo "Sealed -> $OUT  (safe to commit)"
[ "$STACK" = nextcloud ] && echo "Nextcloud admin login: admin / $ADMIN_PW   <- save it in your password manager now; it is not stored anywhere else."
echo "Next: git add $OUT && git commit -m 'seal $STACK' && git push"
