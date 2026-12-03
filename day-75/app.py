from flask import Flask, jsonify
import os
import platform

app = Flask(__name__)

@app.route("/")
def home():
    return jsonify({
        "service": "devops-150-days-capstone",
        "phase": "Capstone Part 2 - Multi-Arch GHCR Release & Validation",
        "day": 75,
        "version": os.getenv("APP_VERSION", "v1.0.0"),
        "arch": platform.machine(),
        "status": "healthy"
    })

@app.route("/health")
def health():
    return jsonify({"status": "ok"}), 200

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
