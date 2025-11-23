#!/bin/bash

# Setup script for local PostgreSQL database

echo "Setting up local PostgreSQL database for TinyLink..."

# Check if PostgreSQL is running
if ! pg_isready > /dev/null 2>&1; then
    echo "❌ PostgreSQL service is not running."
    echo "Please start PostgreSQL:"
    echo "  brew services start postgresql@14"
    echo "  # or"
    echo "  brew services start postgresql"
    exit 1
fi

echo "✅ PostgreSQL is running"

# Create database
DB_NAME="tinylink"
DB_USER="${USER}"

echo "Creating database '$DB_NAME'..."

# Try to create database (ignore error if it already exists)
createdb "$DB_NAME" 2>/dev/null || echo "Database '$DB_NAME' already exists or createdb failed"

# Check if database was created successfully
if psql -lqt | cut -d \| -f 1 | grep -qw "$DB_NAME"; then
    echo "✅ Database '$DB_NAME' is ready"
    
    # Generate connection string
    CONNECTION_STRING="postgresql://${DB_USER}@localhost:5432/${DB_NAME}"
    
    echo ""
    echo "✅ Setup complete!"
    echo ""
    echo "Add this to your .env.local file:"
    echo "DATABASE_URL=${CONNECTION_STRING}"
    echo ""
    echo "Or run this command to add it automatically:"
    echo "echo 'DATABASE_URL=${CONNECTION_STRING}' >> .env.local"
else
    echo "❌ Failed to create database"
    echo "You may need to create it manually:"
    echo "  createdb tinylink"
fi

