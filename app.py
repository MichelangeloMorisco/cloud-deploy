# app.py - Applicazione web minimale da containerizzare e deployare su AWS EC2

from flask import Flask, jsonify
import os
import socket

app = Flask(__name__)

APP_VERSION = "1.0.0"
ENVIRONMENT = os.getenv("ENVIRONMENT", "production")


@app.route("/")
def home():
    return jsonify({
        "app": "Cloud-Deploy",
        "version": APP_VERSION,
        "environment": ENVIRONMENT,
        "hostname": socket.gethostname(),
        "status": "running",
    })


@app.route("/health")
def health():
    return jsonify({"status": "healthy"}), 200


if __name__ == "__main__":
    port = int(os.getenv("PORT", 80))
    app.run(host="0.0.0.0", port=port)
