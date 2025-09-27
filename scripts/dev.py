#!/usr/bin/env python3
"""Development helper script"""
import os
import subprocess
import sys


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
