
"""ShopLite orders-api: DevOps practical assessment service."""

import os
import time

import psycopg2
from flask import Flask, Response, jsonify, request, g
from prometheus_client import (
    CONTENT_TYPE_LATEST,
    Counter,
    Histogram,
    generate_latest,
)

app = Flask(__name__)

REQUESTS = Counter(
    "http_requests_total",
    "Total HTTP requests",
    ["method", "endpoint", "status"],
)

LATENCY = Histogram(
    "http_request_duration_seconds",
    "HTTP request latency",
    ["method", "endpoint"],
)


def get_conn():
    return psycopg2.connect(
        host=os.getenv("DB_HOST", "db"),
        port=int(os.getenv("DB_PORT", "5432")),
        dbname=os.getenv("DB_NAME", "orders"),
        user=os.getenv("DB_USER", "orders"),
        password=os.getenv("DB_PASSWORD", ""),
        connect_timeout=5,
    )


def init_db():
    """Initialize PostgreSQL with connection retries."""
    retries = 15

    for attempt in range(1, retries + 1):
        try:
            with get_conn() as conn:
                with conn.cursor() as cur:
                    cur.execute(
                        """
                        CREATE TABLE IF NOT EXISTS orders (
                            id SERIAL PRIMARY KEY,
                            item TEXT NOT NULL,
                            quantity INTEGER NOT NULL
                                CHECK (quantity > 0),
                            created_at TIMESTAMPTZ DEFAULT now()
                        )
                        """
                    )

            print("Database initialized successfully.")
            return

        except psycopg2.OperationalError as exc:
            print(f"Database attempt {attempt}/{retries} failed: {exc}")

            if attempt == retries:
                raise

            time.sleep(2)


@app.before_request
def start_timer():
    g.start = time.time()


@app.after_request
def record_metrics(response):
    endpoint = request.url_rule.rule if request.url_rule else "unknown"

    if endpoint != "/metrics":
        LATENCY.labels(
            request.method, endpoint
        ).observe(time.time() - g.start)

        REQUESTS.labels(
            request.method,
            endpoint,
            str(response.status_code),
        ).inc()

    return response


@app.get("/health")
def health():
    return jsonify(status="ok"), 200


@app.get("/ready")
def ready():
    try:
        with get_conn() as conn:
            with conn.cursor() as cur:
                cur.execute("SELECT 1")

        return jsonify(status="ready"), 200

    except Exception:
        return jsonify(status="not ready"), 503


@app.get("/orders")
def list_orders():
    with get_conn() as conn:
        with conn.cursor() as cur:
            cur.execute(
                """
                SELECT id, item, quantity, created_at
                FROM orders
                ORDER BY id DESC
                LIMIT 100
                """
            )
            rows = cur.fetchall()

    return jsonify([
        {
            "id": row[0],
            "item": row[1],
            "quantity": row[2],
            "created_at": row[3].isoformat(),
        }
        for row in rows
    ])


@app.post("/orders")
def create_order():
    data = request.get_json(silent=True) or {}

    item = data.get("item")
    quantity = data.get("quantity")

    if (
        not isinstance(item, str)
        or not item.strip()
        or not isinstance(quantity, int)
        or isinstance(quantity, bool)
        or quantity <= 0
    ):
        return jsonify(
            error="'item' (string) and 'quantity' "
                  "(positive integer) are required"
        ), 400

    with get_conn() as conn:
        with conn.cursor() as cur:
            cur.execute(
                """
                INSERT INTO orders (item, quantity)
                VALUES (%s, %s)
                RETURNING id
                """,
                (item.strip(), quantity),
            )

            order_id = cur.fetchone()[0]

    return jsonify(
        id=order_id,
        item=item.strip(),
        quantity=quantity,
    ), 201


@app.get("/metrics")
def metrics():
    return Response(
        generate_latest(),
        mimetype=CONTENT_TYPE_LATEST,
    )


if __name__ == "__main__":
    init_db()

    app.run(
        host="0.0.0.0",
        port=int(os.getenv("PORT", "8080")),
    )
