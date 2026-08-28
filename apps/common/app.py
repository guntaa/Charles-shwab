import json
import logging
import os
import random
import time
import uuid
from flask import Flask, Response, jsonify, request
from prometheus_client import CONTENT_TYPE_LATEST, Counter, Histogram, generate_latest


SERVICE_NAME = os.getenv("SERVICE_NAME", "web-app")
APP_VERSION = os.getenv("APP_VERSION", "dev")
ERROR_RATE = float(os.getenv("ERROR_RATE", "0.03"))


class JsonFormatter(logging.Formatter):
    def format(self, record):
        payload = {
            "severity": record.levelname,
            "message": record.getMessage(),
            "service": SERVICE_NAME,
            "version": APP_VERSION,
        }
        for field in ("request_id", "path", "status", "latency_ms"):
            if hasattr(record, field):
                payload[field] = getattr(record, field)
        return json.dumps(payload)


handler = logging.StreamHandler()
handler.setFormatter(JsonFormatter())
logger = logging.getLogger(SERVICE_NAME)
logger.handlers = [handler]
logger.setLevel(logging.INFO)
logger.propagate = False

app = Flask(__name__)
REQUESTS = Counter(
    "http_requests_total", "HTTP requests", ["service", "method", "path", "status"]
)
LATENCY = Histogram(
    "http_request_duration_seconds", "HTTP request duration", ["service", "path"]
)


@app.get("/")
def index():
    request_id = request.headers.get("X-Request-ID", str(uuid.uuid4()))
    started = time.perf_counter()
    delay = random.uniform(0.01, 0.25)
    time.sleep(delay)
    status = 500 if random.random() < ERROR_RATE else 200
    latency = (time.perf_counter() - started) * 1000
    REQUESTS.labels(SERVICE_NAME, "GET", "/", str(status)).inc()
    LATENCY.labels(SERVICE_NAME, "/").observe(latency / 1000)
    logger.log(
        logging.ERROR if status == 500 else logging.INFO,
        "synthetic application response",
        extra={
            "request_id": request_id,
            "path": "/",
            "status": status,
            "latency_ms": round(latency, 2),
        },
    )
    body = {
        "service": SERVICE_NAME,
        "version": APP_VERSION,
        "request_id": request_id,
        "status": "error" if status == 500 else "ok",
    }
    return jsonify(body), status


@app.get("/healthz")
def health():
    return jsonify({"status": "healthy", "service": SERVICE_NAME})


@app.get("/readyz")
def ready():
    return jsonify({"status": "ready", "service": SERVICE_NAME})


@app.get("/metrics")
def metrics():
    return Response(generate_latest(), mimetype=CONTENT_TYPE_LATEST)
