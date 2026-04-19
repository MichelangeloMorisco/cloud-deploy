#!/bin/bash
# ec2-setup.sh - Script da eseguire UNA VOLTA sulla nuova istanza EC2
# Installa Docker e configura l'ambiente di produzione

set -e

echo "=== Setup istanza EC2 per Cloud-Deploy ==="

# ── Aggiorna il sistema ────────────────────────────────────────────────────────
echo "[1/3] Aggiornamento pacchetti di sistema..."
sudo yum update -y

# ── Installa Docker ───────────────────────────────────────────────────────────
echo "[2/3] Installazione Docker..."
sudo yum install -y docker
sudo systemctl start docker
sudo systemctl enable docker

# Aggiunge l'utente ec2-user al gruppo docker (no sudo per i comandi docker)
sudo usermod -aG docker ec2-user

# ── Configura firewall ────────────────────────────────────────────────────────
echo "[3/3] Configurazione completata."
echo ""
echo "IMPORTANTE: configura il Security Group AWS per aprire la porta 80 (HTTP)"
echo "Setup completato! Disconnettiti e riconnettiti per applicare i permessi Docker."
