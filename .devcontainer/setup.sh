# .devcontainer/setup.sh
#!/bin/bash

echo "🚀 Setting up Temporal MCP Server development environment..."

# Ensure we're in the right directory
cd /workspaces/temporal-mcp-server

# Create necessary directories
mkdir -p .devcontainer/data
mkdir -p .devcontainer/cache
mkdir -p tests
mkdir -p logs

# Create .env file for development if it doesn't exist
if [ ! -f .env ]; then
    echo "Creating .env file for development..."
    cat > .env << 'EOF'
# Development Environment Variables
ENVIRONMENT=development
DEBUG=true
PORT=8000

# Generate these for production deployment
ENCRYPTION_KEY=dev-key-change-in-production
ADMIN_KEY=dev-admin-key-change-in-production

# Data settings
DATA_RETENTION_DAYS=365
ANONYMOUS_MODE=true
MIN_MARKER_INTERVAL_SECONDS=1

# Database (SQLite in development)
DATABASE_PATH=.devcontainer/data/temporal_dev.db

# Logging
LOG_LEVEL=DEBUG
EOF
    echo "✅ Created .env file (remember to set proper keys for production)"
fi

# Install additional development tools
echo "📦 Installing additional development tools..."
pip install --user \
    ipython \
    jupyter \
    httpie \
    pytest-cov \
    pytest-watch \
    mypy

# Set up pre-commit hooks if git repo exists
if [ -d .git ]; then
    echo "🔧 Setting up pre-commit hooks..."
    pip install --user pre-commit
    cat > .pre-commit-config.yaml << 'EOF'
repos:
  - repo: https://github.com/psf/black
    rev: 23.7.0
    hooks:
      - id: black
        args: [--line-length=100]
  
  - repo: https://github.com/pycqa/isort
    rev: 5.12.0
    hooks:
      - id: isort
        args: [--profile=black]
  
  - repo: https://github.com/pycqa/flake8
    rev: 6.0.0
    hooks:
      - id: flake8
        args: [--max-line-length=100]
  
  - repo: https://github.com/pre-commit/mirrors-mypy
    rev: v1.5.1
    hooks:
      - id: mypy
        additional_dependencies: [types-all]
EOF
    
    # Install the hooks (will run when user commits)
    /home/vscode/.local/bin/pre-commit install
fi

# Create a simple test to verify everything works
if [ ! -f tests/test_basic.py ]; then
    echo "🧪 Creating basic test structure..."
    cat > tests/__init__.py << 'EOF'
# Test package
EOF

    cat > tests/test_basic.py << 'EOF'
"""Basic tests for the Temporal MCP Server"""
import pytest
import os
from pathlib import Path

def test_environment_setup():
    """Test that the development environment is properly configured"""
    assert os.getenv('ENVIRONMENT') == 'development'
    assert os.getenv('DEBUG') == 'true'

def test_data_directory_exists():
    """Test that data directory is created"""
    data_dir = Path('.devcontainer/data')
    assert data_dir.exists()
    assert data_dir.is_dir()

def test_can_import_modules():
    """Test that we can import required modules"""
    import sqlite3
    import json
    import asyncio
    # These should not raise ImportError
    assert True
EOF
fi

# Create development scripts
echo "📝 Creating development helper scripts..."

cat > scripts/dev.py << 'EOF'
#!/usr/bin/env python3
"""Development helper script"""
import subprocess
import sys
import os

def run_server():
    """Run the development server with hot reload"""
    print("🚀 Starting Temporal MCP Server in development mode...")
    env = os.environ.copy()
    env['PYTHONPATH'] = '/workspaces/temporal-mcp-server'
    
    subprocess.run([
        sys.executable, 
        'hosted_temporal_mcp.py'
    ], env=env)

def run_tests():
    """Run the test suite"""
    print("🧪 Running tests...")
    subprocess.run([sys.executable, '-m', 'pytest', 'tests/', '-v'])

def run_tests_watch():
    """Run tests in watch mode"""
    print("👀 Running tests in watch mode...")
    subprocess.run([sys.executable, '-m', 'pytest-watch', 'tests/'])

def lint_code():
    """Run linting and formatting"""
    print("🔍 Running code quality checks...")
    subprocess.run([sys.executable, '-m', 'black', '.', '--line-length=100'])
    subprocess.run([sys.executable, '-m', 'isort', '.'])
    subprocess.run([sys.executable, '-m', 'flake8', '.', '--max-line-length=100'])

def check_mcp():
    """Test MCP server with inspector"""
    print("🔍 Opening MCP Inspector...")
    print("Run this command in a new terminal:")
    print("npx @modelcontextprotocol/inspector http://localhost:8000/mcp")

if __name__ == '__main__':
    if len(sys.argv) < 2:
        print("Usage: python scripts/dev.py [server|test|test-watch|lint|mcp]")
        sys.exit(1)
    
    command = sys.argv[1]
    if command == 'server':
        run_server()
    elif command == 'test':
        run_tests()
    elif command == 'test-watch':
        run_tests_watch()
    elif command == 'lint':
        lint_code()
    elif command == 'mcp':
        check_mcp()
    else:
        print(f"Unknown command: {command}")
        sys.exit(1)
EOF

chmod +x scripts/dev.py

# Create production deployment script
cat > scripts/deploy.py << 'EOF'
#!/usr/bin/env python3
"""Railway deployment helper"""
import subprocess
import sys
import os

def check_railway_cli():
    """Check if Railway CLI is installed and logged in"""
    try:
        result = subprocess.run(['railway', 'status'], capture_output=True, text=True)
        if result.returncode != 0:
            print("❌ Railway CLI not logged in. Run: railway login")
            return False
        return True
    except FileNotFoundError:
        print("❌ Railway CLI not found. Install with: npm install -g @railway/cli")
        return False

def deploy():
    """Deploy to Railway"""
    if not check_railway_cli():
        return
    
    print("🚂 Deploying to Railway...")
    
    # Check if we're in a Railway project
    if not os.path.exists('.railway'):
        print("Creating new Railway project...")
        subprocess.run(['railway', 'init'])
    
    # Set production environment variables
    print("Setting production environment variables...")
    subprocess.run(['railway', 'variables', 'set', 'ENVIRONMENT=production'])
    subprocess.run(['railway', 'variables', 'set', 'DEBUG=false'])
    
    # Deploy
    subprocess.run(['railway', 'up'])
    
    print("✅ Deployment complete!")
    print("🔗 Get your URL with: railway domain")

if __name__ == '__main__':
    deploy()
EOF

chmod +x scripts/deploy.py

# Create VS Code launch configurations
mkdir -p .vscode
cat > .vscode/launch.json << 'EOF'
{
    "version": "0.2.0",
    "configurations": [
        {
            "name": "Debug MCP Server",
            "type": "python",
            "request": "launch",
            "program": "${workspaceFolder}/hosted_temporal_mcp.py",
            "console": "integratedTerminal",
            "envFile": "${workspaceFolder}/.env",
            "env": {
                "PYTHONPATH": "${workspaceFolder}"
            }
        },
        {
            "name": "Run Tests",
            "type": "python", 
            "request": "launch",
            "module": "pytest",
            "args": ["tests/", "-v"],
            "console": "integratedTerminal",
            "envFile": "${workspaceFolder}/.env"
        }
    ]
}
EOF

cat > .vscode/tasks.json << 'EOF'
{
    "version": "2.0.0",
    "tasks": [
        {
            "label": "Start MCP Server",
            "type": "shell",
            "command": "python",
            "args": ["scripts/dev.py", "server"],
            "group": "build",
            "presentation": {
                "echo": true,
                "reveal": "always",
                "panel": "new"
            }
        },
        {
            "label": "Run Tests",
            "type": "shell", 
            "command": "python",
            "args": ["scripts/dev.py", "test"],
            "group": "test"
        },
        {
            "label": "Deploy to Railway",
            "type": "shell",
            "command": "python", 
            "args": ["scripts/deploy.py"],
            "group": "build"
        }
    ]
}
EOF

# Create README for development
cat > README-Development.md << 'EOF'
# Development Guide

## Quick Start

1. Open in VS Code with Dev Containers extension
2. Open Command Palette (Ctrl+Shift+P) → "Dev Containers: Reopen in Container"
3. Wait for setup to complete
4. Run: `python scripts/dev.py server`
5. Test: http://localhost:8000

## Development Commands

```bash
# Start development server
python scripts/dev.py server

# Run tests
python scripts/dev.py test

# Run tests in watch mode
python scripts/dev.py test-watch

# Lint and format code
python scripts/dev.py lint

# Test MCP integration
python scripts/dev.py mcp
```

## VS Code Integration

- **F5**: Debug MCP Server
- **Ctrl+Shift+P** → "Tasks: Run Task" → "Start MCP Server"
- **Ctrl+Shift+P** → "Tasks: Run Task" → "Run Tests"

## Railway Deployment

```bash
# Deploy to Railway
python scripts/deploy.py

# Check deployment status
railway status

# View logs
railway logs

# Get your URL
railway domain
```

## File Structure

```
temporal-mcp-server/
├── .devcontainer/          # Development container config
├── .vscode/                # VS Code settings
├── scripts/                # Development helpers
├── tests/                  # Test suite
├── hosted_temporal_mcp.py  # Main server
├── requirements.txt        # Production dependencies  
├── requirements-dev.txt    # Development dependencies
└── .env                    # Environment variables
```

## Environment Variables

Development (automatic):
- `ENVIRONMENT=development`
- `DEBUG=true` 
- `DATABASE_PATH=.devcontainer/data/temporal_dev.db`

Production (set in Railway):
- `ENCRYPTION_KEY` - Generate securely
- `ADMIN_KEY` - Generate securely
- `ENVIRONMENT=production`

## Testing MCP Integration

1. Start server: `python scripts/dev.py server`
2. Open inspector: `npx @modelcontextprotocol/inspector http://localhost:8000/mcp`
3. Test tools: `mark_temporal_moment`, `recall_temporal_markers`

The devcontainer provides a complete development environment with zero local setup required!
EOF

echo ""
echo "✅ Development environment setup complete!"
echo ""
echo "🎉 You can now:"
echo "   • Run the server: python scripts/dev.py server"
echo "   • Run tests: python scripts/dev.py test"
echo "   • Deploy to Railway: python scripts/deploy.py"
echo "   • Debug with F5 in VS Code"
echo ""
echo "📖 See README-Development.md for detailed instructions"