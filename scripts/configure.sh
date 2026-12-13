#!/usr/bin/env bash
# One-time setup: points every Argo CD app at YOUR Git repo and fills in your domain / GCP project.
# Usage: cp config.env.example config.env && nano config.env && bash scripts/configure.sh
set -euo pipefail
REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)"; cd "$REPO_DIR"
[ -f config.env ] || { echo "Create config.env first: cp config.env.example config.env"; exit 1; }
# Read config.env line by line (forgives spaces around "=", quotes and comments; names the bad line).
n=0
while IFS= read -r line || [ -n "$line" ]; do
  n=$((n+1)); line="${line%%#*}"; line="${line//$'\r'/}"
  [[ "$line" =~ ^[[:space:]]*$ ]] && continue
  if [[ "$line" =~ ^[[:space:]]*([A-Z_]+)[[:space:]]*=[[:space:]]*[\"\']?([^\"\'[:space:]]*)[\"\']?[[:space:]]*$ ]]; then
    printf -v "${BASH_REMATCH[1]}" '%s' "${BASH_REMATCH[2]}"
  else
    echo "config.env line $n should look like NAME=value (no spaces): $line"; exit 1
  fi
done < config.env
: "${GITHUB_REPO_URL:?set GITHUB_REPO_URL in config.env}"
REPO_PATH="${GITHUB_REPO_URL#https://github.com/}"; REPO_PATH="${REPO_PATH%.git}"
FILES=$(grep -rlE 'YOUR-GITHUB-USER|YOUR-GCP-PROJECT|example\.com|your-lab-backups-CHANGE-ME|your-tfstate-bucket-CHANGE-ME' \
        --include='*.yaml' --include='*.yml' --include='*.md' --include='*.sh' --include='*.tf' . | grep -v -e '^./config.env' -e '^./scripts/configure.sh$' || true)
for f in $FILES; do
  sed -i \
    -e "s#https://github.com/YOUR-GITHUB-USER/YOUR-LAB-REPO.git#${GITHUB_REPO_URL}#g" \
    -e "s#YOUR-GITHUB-USER/YOUR-LAB-REPO#${REPO_PATH}#g" \
    -e "s#YOUR-GCP-PROJECT#${GCP_PROJECT:-YOUR-GCP-PROJECT}#g" \
    -e "s#your-lab-backups-CHANGE-ME#${BACKUP_BUCKET:-your-lab-backups-CHANGE-ME}#g" \
    -e "s#your-tfstate-bucket-CHANGE-ME#${TFSTATE_BUCKET:-your-tfstate-bucket-CHANGE-ME}#g" \
    -e "s#example\.com#${DOMAIN:-example.com}#g" "$f"
done
echo "Configured $(echo "$FILES" | wc -w) files for ${REPO_PATH}."
echo "Next: git add -A && git commit -m 'configure lab' && git push   (Argo CD reads from your repo)"
