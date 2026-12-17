FROM docker.io/library/ubuntu:26.04

ARG DEBIAN_FRONTEND=noninteractive

COPY --from=ghcr.io/astral-sh/uv:latest /uv /uvx /usr/local/bin/

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    network-manager \
    iptables \
    psmisc \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app
ENV PYTHONUNBUFFERED=1

COPY .python-version pyproject.toml uv.lock ./
RUN uv sync --frozen --no-dev --no-cache

COPY main.py run.sh README.md src.*.so ./
RUN --mount=type=bind,source=.,target=/tmp/ctx if [ -f /tmp/ctx/yolo26n.onnx ]; then cp /tmp/ctx/yolo26n.onnx /app/; fi
COPY scripts/ ./scripts/
COPY src/web/templates/ ./src/web/templates/
COPY src/web/static/ ./src/web/static/
COPY src/devices/wifi/ui/ ./src/devices/wifi/ui/

RUN mkdir -p /app/data

EXPOSE 8080

CMD ["/app/.venv/bin/python", "main.py"]
