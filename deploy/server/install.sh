#!/bin/bash
# VM startup script (runs as root on every boot; safe to run again).
# Installs Docker, adds swap, installs the systemd timers and starts the stack.
set -euo pipefail
exec > >(tee -a /var/log/kaladrius-install.log) 2>&1
echo "== $(date -u) install.sh"

# 1 GB of swap: the e2-micro has only 1 GB of RAM.
if [ ! -f /swapfile ]; then
  fallocate -l 1G /swapfile && chmod 600 /swapfile && mkswap /swapfile
  echo '/swapfile none swap sw 0 0' >> /etc/fstab
fi
swapon -a

if ! command -v docker >/dev/null || ! docker compose version >/dev/null 2>&1; then
  apt-get update -q
  DEBIAN_FRONTEND=noninteractive apt-get install -y -q docker.io docker-compose curl
fi
systemctl enable --now docker

DIR=/opt/kaladrius
REGISTRY=us-east1-docker.pkg.dev
# The image is in the Artifact Registry of the VM's own project, unless GOOGLE_CLOUD_PROJECT
# (environment or .env) names another: the same rule as common.sh, which gets it from here.
GOOGLE_CLOUD_PROJECT=${GOOGLE_CLOUD_PROJECT:-$(grep -m1 '^GOOGLE_CLOUD_PROJECT=' "$DIR/.env" 2>/dev/null \
  | cut -d= -f2- || true)}
GOOGLE_CLOUD_PROJECT=${GOOGLE_CLOUD_PROJECT:-$(curl -sf --retry 2 -H "Metadata-Flavor: Google" \
  "http://metadata.google.internal/computeMetadata/v1/project/project-id" || true)}
if [ -z "$GOOGLE_CLOUD_PROJECT" ]; then
  echo "The Google Cloud project is unknown (the metadata server did not answer); trying again on the next boot."
  exit 0
fi
export GOOGLE_CLOUD_PROJECT
APP_IMAGE="$REGISTRY/$GOOGLE_CLOUD_PROJECT/kaladrius/app:latest"
mkdir -p "$DIR"
token=$(curl -sf -H "Metadata-Flavor: Google" \
  "http://metadata.google.internal/computeMetadata/v1/instance/service-accounts/default/token" \
  | grep -o '"access_token":"[^"]*"' | cut -d'"' -f4)
echo "$token" | docker login -u oauth2accesstoken --password-stdin "https://$REGISTRY" >/dev/null
if ! docker pull -q "$APP_IMAGE" >/dev/null; then
  echo "Image not published to Artifact Registry yet; trying again on the next boot."
  exit 0
fi

# The rest of the deploy files (and the newest version of the scripts) come from the image.
source /dev/stdin <<<"$(docker run --rm --entrypoint cat "$APP_IMAGE" /app/deploy/server/common.sh)"
extract_deploy_files

install_schedules
"$DIR/bin/update.sh" --force
