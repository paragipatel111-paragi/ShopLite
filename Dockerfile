# Build stage
FROM python:3.12-slim AS builder

WORKDIR /build

RUN apt-get update \
    && apt-get upgrade -y --no-install-recommends \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

COPY app/requirements.txt .

RUN pip install --no-cache-dir --prefix=/install -r requirements.txt

# Production stage
FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1
ENV PORT=8080

WORKDIR /app

RUN apt-get update \
    && apt-get upgrade -y --no-install-recommends \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/* \
    && groupadd -g 10001 appgroup \
    && useradd -u 10001 -g appgroup -m appuser

COPY --from=builder /install /usr/local
COPY app/ /app/app/

USER 10001:10001

EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=5s \
    --start-period=20s --retries=3 \
    CMD python -c "import urllib.request; urllib.request.urlopen('http://127.0.0.1:8080/health', timeout=3)" || exit 1

CMD ["sh", "-c", "python -c 'from app.app import init_db; init_db()' && exec gunicorn --chdir /app/app -b 0.0.0.0:${PORT} -w 2 app:app"]