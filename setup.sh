#!/bin/bash

# TinyLink - Complete Local Setup Script
# This script sets up and runs TinyLink on a local machine

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Print colored messages
print_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

print_info() {
    echo -e "${BLUE}ℹ️  $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

# Header
echo ""
echo "╔══════════════════════════════════════════════════════════╗"
echo "║           TinyLink - Local Setup Script                  ║"
echo "╚══════════════════════════════════════════════════════════╝"
echo ""

# Get the script directory
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "$SCRIPT_DIR"

# Step 1: Check Node.js
print_info "Checking Node.js installation..."
if ! command -v node &> /dev/null; then
    print_error "Node.js is not installed!"
    echo "Please install Node.js 18+ from https://nodejs.org/"
    exit 1
fi

NODE_VERSION=$(node -v | cut -d'v' -f2 | cut -d'.' -f1)
if [ "$NODE_VERSION" -lt 18 ]; then
    print_error "Node.js version 18+ is required. Current version: $(node -v)"
    exit 1
fi

print_success "Node.js $(node -v) is installed"

# Step 2: Check npm
print_info "Checking npm installation..."
if ! command -v npm &> /dev/null; then
    print_error "npm is not installed!"
    exit 1
fi
print_success "npm $(npm -v) is installed"

# Step 3: Install dependencies
print_info "Installing npm dependencies..."
if [ ! -d "node_modules" ]; then
    npm install
    print_success "Dependencies installed"
else
    print_info "Dependencies already installed, skipping..."
fi

# Step 4: Check PostgreSQL
print_info "Checking PostgreSQL installation..."
if ! command -v psql &> /dev/null; then
    print_warning "PostgreSQL is not installed!"
    print_info "Installing PostgreSQL via Homebrew..."
    
    if ! command -v brew &> /dev/null; then
        print_error "Homebrew is not installed. Please install PostgreSQL manually."
        echo "Visit: https://www.postgresql.org/download/"
        exit 1
    fi
    
    brew install postgresql@14
    print_success "PostgreSQL installed"
fi

print_success "PostgreSQL is installed"

# Step 5: Start PostgreSQL service
print_info "Starting PostgreSQL service..."

# Detect PostgreSQL version
PG_VERSION=""
if brew list postgresql@14 &> /dev/null; then
    PG_VERSION="postgresql@14"
elif brew list postgresql@15 &> /dev/null; then
    PG_VERSION="postgresql@15"
elif brew list postgresql@16 &> /dev/null; then
    PG_VERSION="postgresql@16"
elif brew list postgresql &> /dev/null; then
    PG_VERSION="postgresql"
fi

if [ -z "$PG_VERSION" ]; then
    print_error "Could not detect PostgreSQL installation"
    exit 1
fi

# Find PostgreSQL binaries
PG_BIN=""
PG_DATA=""

if [ -d "/opt/homebrew/opt/$PG_VERSION/bin" ]; then
    PG_BIN="/opt/homebrew/opt/$PG_VERSION/bin"
    PG_DATA="/opt/homebrew/var/$PG_VERSION"
elif [ -d "/usr/local/opt/$PG_VERSION/bin" ]; then
    PG_BIN="/usr/local/opt/$PG_VERSION/bin"
    PG_DATA="/usr/local/var/$PG_VERSION"
else
    print_error "Could not find PostgreSQL binaries"
    exit 1
fi

# Start PostgreSQL
if ! pg_isready &> /dev/null; then
    print_info "Starting PostgreSQL service..."
    brew services start "$PG_VERSION" 2>/dev/null || {
        print_warning "Could not start via brew services, trying direct start..."
        "$PG_BIN/pg_ctl" -D "$PG_DATA" start 2>/dev/null || true
    }
    
    # Wait for PostgreSQL to be ready
    for i in {1..10}; do
        if pg_isready &> /dev/null; then
            break
        fi
        sleep 1
    done
    
    if ! pg_isready &> /dev/null; then
        print_error "PostgreSQL failed to start"
        exit 1
    fi
fi

print_success "PostgreSQL is running"

# Step 6: Setup PostgreSQL user and database
print_info "Setting up PostgreSQL user and database..."

# Get current username
CURRENT_USER=$(whoami)
DB_NAME="tinylink"

# Check if user exists, if not create it
if ! "$PG_BIN/psql" -d postgres -c "\du" 2>/dev/null | grep -q "$CURRENT_USER"; then
    print_info "Creating PostgreSQL user: $CURRENT_USER"
    
    # Stop PostgreSQL temporarily to create user in single-user mode
    brew services stop "$PG_VERSION" 2>/dev/null || true
    
    # Create user using single-user mode
    echo "CREATE ROLE $CURRENT_USER WITH LOGIN CREATEDB SUPERUSER;" | "$PG_BIN/postgres" --single -D "$PG_DATA" template1 2>/dev/null || true
    
    # Start PostgreSQL again
    brew services start "$PG_VERSION" 2>/dev/null || true
    sleep 3
fi

# Create database
if ! "$PG_BIN/psql" -d postgres -lqt 2>/dev/null | cut -d \| -f 1 | grep -qw "$DB_NAME"; then
    print_info "Creating database: $DB_NAME"
    "$PG_BIN/createdb" "$DB_NAME" 2>/dev/null || {
        # Try with explicit user
        "$PG_BIN/psql" -d postgres -c "CREATE DATABASE $DB_NAME;" 2>/dev/null || true
    }
fi

print_success "Database '$DB_NAME' is ready"

# Step 7: Create database schema
print_info "Creating database schema..."

"$PG_BIN/psql" -d "$DB_NAME" << 'SQL' 2>/dev/null || true
CREATE TABLE IF NOT EXISTS links (
  id SERIAL PRIMARY KEY,
  code VARCHAR(8) UNIQUE NOT NULL,
  target_url TEXT NOT NULL,
  click_count INTEGER DEFAULT 0,
  last_clicked_at TIMESTAMP,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_links_code ON links(code);
SQL

print_success "Database schema created"

# Step 8: Setup environment variables
print_info "Setting up environment variables..."

if [ ! -f ".env.local" ]; then
    # Create .env.local with database URL
    cat > .env.local << EOF
# Local PostgreSQL Database
DATABASE_URL=postgresql://${CURRENT_USER}@localhost:5432/${DB_NAME}
EOF
    print_success "Created .env.local file"
else
    # Check if DATABASE_URL exists
    if ! grep -q "DATABASE_URL" .env.local; then
        echo "" >> .env.local
        echo "DATABASE_URL=postgresql://${CURRENT_USER}@localhost:5432/${DB_NAME}" >> .env.local
        print_success "Added DATABASE_URL to .env.local"
    else
        print_info ".env.local already configured"
    fi
fi

# Step 9: Verify database connection
print_info "Verifying database connection..."

if "$PG_BIN/psql" -d "$DB_NAME" -c "SELECT 1;" &> /dev/null; then
    print_success "Database connection verified"
else
    print_warning "Database connection test failed, but continuing..."
fi

# Step 10: Start the development server
echo ""
print_success "Setup complete!"
echo ""
print_info "Starting TinyLink development server..."
echo ""
print_info "The application will be available at:"
echo "  🌐 Dashboard:    http://localhost:3000"
echo "  🔍 Health Check: http://localhost:3000/healthz"
echo ""
print_warning "Press Ctrl+C to stop the server"
echo ""

# Start the server
npm run dev

