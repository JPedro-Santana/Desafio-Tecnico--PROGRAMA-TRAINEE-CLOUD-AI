# syntax=docker/dockerfile:1

# Stage 1: keep dependency installation isolated and cacheable.
FROM python:3.12-slim AS builder

# Avoid Python bytecode files and ensure logs are printed immediately.
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

WORKDIR /build

# Install Python dependencies into a virtual environment that can be copied later.
COPY requirements.txt .
RUN python -m venv /opt/venv \
    && /opt/venv/bin/pip install --no-cache-dir --upgrade pip \
    && /opt/venv/bin/pip install --no-cache-dir -r requirements.txt

# Stage 2: small runtime image with only the app and installed dependencies.
FROM python:3.12-slim AS runtime

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PATH="/opt/venv/bin:$PATH"

WORKDIR /app

# Create a non-root user to reduce container runtime privileges.
RUN groupadd --system appuser \
    && useradd --system --gid appuser --home-dir /app appuser

# Reuse dependencies from the builder stage instead of installing in runtime.
COPY --from=builder /opt/venv /opt/venv

# Copy only the application files required to run the API.
COPY app.py .
COPY scripts/healthcheck.sh ./scripts/healthcheck.sh

# Make the healthcheck script executable before dropping privileges.
RUN chmod +x ./scripts/healthcheck.sh \
    && chown -R appuser:appuser /app

USER appuser

# Flask listens on port 5000 in app.py.
EXPOSE 5000

HEALTHCHECK --interval=30s --timeout=3s --retries=3 CMD ["./scripts/healthcheck.sh"]

# Run the Flask API.
CMD ["python", "app.py"]
