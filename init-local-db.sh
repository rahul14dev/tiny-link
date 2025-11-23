#!/bin/bash
# Initialize and setup local PostgreSQL

echo "Setting up local PostgreSQL..."

# Find PostgreSQL bin directory
PG_BIN=$(brew --prefix postgresql@14)/bin 2>/dev/null || $(brew --prefix postgresql)/bin 2>/dev/null || echo "/opt/homebrew/opt/postgresql@14/bin"

# Stop PostgreSQL
brew services stop postgresql@14 2>/dev/null || true

# Initialize if needed
if [ ! -d "/opt/homebrew/var/postgresql@14" ]; then
    echo "Initializing PostgreSQL..."
    $PG_BIN/initdb -D /opt/homebrew/var/postgresql@14 --auth-local=trust --auth-host=md5
fi

# Start PostgreSQL
brew services start postgresql@14

# Wait for it to start
sleep 3

# Create database
$PG_BIN/createdb tinylink 2>/dev/null || echo "Database may already exist"

echo "✅ Setup complete!"
echo "Database: tinylink"
echo "Connection: postgresql:///tinylink"
