from flask import Flask, jsonify
import os

app = Flask(__name__)

@app.route("/")
def home():
    return jsonify({
        "service": "devops-150-days-capstone-api",
        "phase": "Capstone Part 1 - Full CI Pipeline",
        "day": 74,
        "version": os.getenv("APP_VERSION", "v1.0.0"),
        "status": "healthy"
    })

@app.route("/health")
def health():
    return jsonify({"status": "ok"}), 200

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
