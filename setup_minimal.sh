#!/bin/bash
# setup_minimal.sh
# Generates a minimal Python MVC Docker + GitHub Actions setup

set -e

APP_DIR="$(pwd)"

echo "Creating minimal Python MVC Docker setup in $APP_DIR"

# -----------------------------
# 1. Dockerfile
# -----------------------------
cat > "$APP_DIR/Dockerfile" <<'EOF'
FROM python:3.11-slim

WORKDIR /app

COPY requirements.txt .

RUN pip install --no-cache-dir -r requirements.txt

COPY . .

EXPOSE 3000

CMD ["gunicorn", "--bind", "0.0.0.0:3000", "runserver:app"]
EOF

echo "Dockerfile created."

# -----------------------------
# 2. docker-compose.yml
# -----------------------------
cat > "$APP_DIR/docker-compose.yml" <<'EOF'
version: "3.8"

services:
  python-mvc:
    build: .
    container_name: python-mvc
    ports:
      - "3000:3000"
    restart: unless-stopped
    volumes:
      - .:/app
EOF

echo "docker-compose.yml created."

# -----------------------------
# 3. GitHub Actions deploy.yml
# -----------------------------
mkdir -p "$APP_DIR/.github/workflows"

cat > "$APP_DIR/.github/workflows/deploy.yml" <<'EOF'
name: Deploy to DigitalOcean Droplet

on:
  push:
    branches:
      - main

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - name: Checkout code
        uses: actions/checkout@v4

      - name: Deploy with SSH and pull latest code
        uses: appleboy/ssh-action@v1
        with:
          host: $${{ secrets.SSH_HOST }}
          username: $${{ secrets.SSH_USERNAME }}
          key: $${{ secrets.SSH_KEY }}
          script: |
            cd /var/www/python_mvc || exit 1
            git reset --hard
            git pull origin main

            docker-compose down
            docker-compose up -d --build
EOF

echo "GitHub Actions workflow created."

echo "Minimal setup generation complete!"
echo "Next steps: Adjust secrets in GitHub, then push and deploy."

