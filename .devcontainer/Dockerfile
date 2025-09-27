FROM python:3.11-slim

# Install system dependencies
RUN apt-get update && apt-get install -y \
    git \
    curl \
    wget \
    build-essential \
    sqlite3 \
    nodejs \
    npm \
    && rm -rf /var/lib/apt/lists/*

# Create non-root user for development
RUN groupadd --gid 1000 vscode \
    && useradd --uid 1000 --gid vscode --shell /bin/bash --create-home vscode

# Set up Python environment
ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1

# Install Python dependencies
COPY requirements.txt /tmp/
COPY requirements-dev.txt /tmp/
RUN pip install --upgrade pip \
    && pip install -r /tmp/requirements.txt \
    && pip install -r /tmp/requirements-dev.txt

# Install Railway CLI for deployment
RUN npm install -g @railway/cli

# Install Claude MCP inspector for testing
RUN npm install -g @modelcontextprotocol/inspector

# Create application directory
WORKDIR /workspaces/temporal-mcp-server

# Create data directory for SQLite
RUN mkdir -p /app/data && chown -R vscode:vscode /app

# Switch to non-root user
USER vscode

# Create Python cache directory
RUN mkdir -p /home/vscode/.cache/pip

# Set up git for the user (will be overridden by actual user config)
RUN git config --global user.name "Developer" \
    && git config --global user.email "dev@example.com" \
    && git config --global init.defaultBranch main