# Build from the AEQUITAS project root.
FROM python:3.13-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1

WORKDIR /app/backend

# Runtime library used by some scientific/geospatial Python wheels.
RUN apt-get update && apt-get install -y --no-install-recommends \
    libgomp1 \
    && rm -rf /var/lib/apt/lists/*

# The supplied requirements.txt is UTF-16 LE; convert it before pip reads it.
COPY backend/requirements.txt /tmp/requirements.txt.utf16
RUN iconv -f UTF-16 -t UTF-8 /tmp/requirements.txt.utf16 > /tmp/requirements.txt \
    && python -m pip install --upgrade pip \
    && pip install -r /tmp/requirements.txt \
    && rm -f /tmp/requirements.txt /tmp/requirements.txt.utf16

# Copy backend and frontend. app.py serves the frontend from ../frontend.
COPY backend/ ./
COPY frontend/ /app/frontend/

EXPOSE 5000

# One worker avoids duplicating any in-process scheduled/background work.
CMD ["gunicorn", "--bind", "0.0.0.0:5000", "--workers", "1", "--threads", "4", "--timeout", "120", "app:app"]
