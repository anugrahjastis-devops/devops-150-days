from flask import Flask, jsonify
import os

app = Flask(__name__)

@app.route("/")
def home():
    return jsonify({
        "service": "devops-150-days-devsecops-api",
        "day": 73,
        "security_controls": [
            "gitleaks-secret-scan",
            "trivy-cve-scan",
            "cyclonedx-spdx-sbom",
            "cosign-image-signing",
            "slsa-build-provenance"
        ],
        "version": os.getenv("APP_VERSION", "v1.0.0"),
        "status": "running"
    })

@app.route("/health")
def health():
    return jsonify({"status": "healthy"}), 200

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
