#!/bin/bash
# deploy.sh - Script di deploy su AWS EC2
# Prerequisiti: AWS CLI configurato, Docker installato sull'istanza EC2

set -e  # Interrompi se un comando fallisce

# ── Configurazione ─────────────────────────────────────────────────────────────
APP_NAME="cloud-deploy"
AWS_REGION="eu-west-1"
EC2_USER="ec2-user"
IMAGE_TAG="latest"

# Legge le variabili d'ambiente dal file .env se presente
if [ -f .env ]; then
  export $(grep -v '^#' .env | xargs)
fi

# Controlla che le variabili necessarie siano impostate
if [ -z "$EC2_HOST" ] || [ -z "$EC2_KEY_PATH" ]; then
  echo "Errore: imposta EC2_HOST e EC2_KEY_PATH nel file .env"
  exit 1
fi

echo "=== Cloud-Deploy: avvio deploy su EC2 ==="

# ── Step 1: Build immagine Docker ─────────────────────────────────────────────
echo "[1/4] Build immagine Docker..."
docker build -t "$APP_NAME:$IMAGE_TAG" .
echo "      Build completata."

# ── Step 2: Salva e trasferisci immagine sull'istanza EC2 ─────────────────────
echo "[2/4] Trasferimento immagine su EC2..."
docker save "$APP_NAME:$IMAGE_TAG" | gzip | \
  ssh -i "$EC2_KEY_PATH" "$EC2_USER@$EC2_HOST" "gunzip | docker load"
echo "      Trasferimento completato."

# ── Step 3: Ferma il container precedente (se esiste) ─────────────────────────
echo "[3/4] Aggiornamento container in esecuzione..."
ssh -i "$EC2_KEY_PATH" "$EC2_USER@$EC2_HOST" \
  "docker stop $APP_NAME 2>/dev/null || true && docker rm $APP_NAME 2>/dev/null || true"

# ── Step 4: Avvia il nuovo container ──────────────────────────────────────────
echo "[4/4] Avvio nuovo container..."
ssh -i "$EC2_KEY_PATH" "$EC2_USER@$EC2_HOST" \
  "docker run -d \
    --name $APP_NAME \
    --restart unless-stopped \
    -p 80:80 \
    -e ENVIRONMENT=production \
    $APP_NAME:$IMAGE_TAG"

echo ""
echo "Deploy completato con successo!"
echo "App disponibile su: http://$EC2_HOST"
