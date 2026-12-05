import os

import redis
from flask import Flask, jsonify

app = Flask(__name__)

# Reached by container name on the shared Docker network, not by IP.
r = redis.Redis(
    host=os.environ.get("REDIS_HOST", "redis"),
    port=6379,
    decode_responses=True,
)


@app.route("/")
def index():
    visits = r.incr("visits")
    return jsonify(message="Hello from Flask + Redis!", visits=visits)


@app.route("/health")
def health():
    r.ping()
    return jsonify(status="ok")


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
