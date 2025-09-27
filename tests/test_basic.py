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
