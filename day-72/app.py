from flask import Flask, jsonify
import os
import platform

app = Flask(__name__)

@app.route("/")
def home():
    return jsonify({
        "service": "devops-150-days-multiarch-api",
        "day": 72,
        "architecture": platform.machine(),
        "platform": platform.platform(),
        "version": os.getenv("APP_VERSION", "v1.0.0"),
        "status": "running"
    })

@app.route("/health")
def health():
    return jsonify({"status": "healthy", "arch": platform.machine()}), 200

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
