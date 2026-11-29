from flask import Flask, jsonify
import os
import getpass

app = Flask(__name__)

@app.route("/")
def home():
    return jsonify({
        "service": "devops-150-days-hardened-api",
        "day": 71,
        "running_user": getpass.getuser(),
        "uid": os.getuid(),
        "status": "running"
    })

@app.route("/health")
def health():
    return jsonify({"status": "healthy"}), 200

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
