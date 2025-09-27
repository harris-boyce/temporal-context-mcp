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
