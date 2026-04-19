# ── Stage 1: Builder ──────────────────────────────────────────────────────────
# Installa le dipendenze in un ambiente separato
FROM python:3.11-slim AS builder

WORKDIR /build

# Copia solo il file delle dipendenze per sfruttare la cache di Docker
COPY requirements.txt .

# Installa le dipendenze in una directory locale (no system-wide)
RUN pip install --upgrade pip && \
    pip install --prefix=/install --no-cache-dir -r requirements.txt


# ── Stage 2: Runner ───────────────────────────────────────────────────────────
# Immagine finale leggera: niente tool di build, solo il necessario
FROM python:3.11-slim AS runner

# Metadati immagine
LABEL maintainer="MichelangeloMorisco"
LABEL version="1.0.0"
LABEL description="Cloud-Deploy: app containerizzata per AWS EC2"

WORKDIR /app

# Utente non-root per sicurezza (best practice produzione)
RUN useradd --no-create-home --shell /bin/false appuser

# Copia le dipendenze già installate dallo stage builder
COPY --from=builder /install /usr/local

# Copia il codice sorgente
COPY app.py .

# Variabili d'ambiente di default
ENV ENVIRONMENT=production
ENV PORT=80

# Permessi all'utente non-root
RUN chown -R appuser:appuser /app
USER appuser

# Esponi la porta
EXPOSE 80

# Health check integrato
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
    CMD python -c "import urllib.request; urllib.request.urlopen('http://localhost:80/health')"

# Avvio con Gunicorn (server WSGI production-ready)
CMD ["python", "-m", "gunicorn", "--bind", "0.0.0.0:80", "--workers", "2", "app:app"]
