#!/bin/bash

# TinyLink - Run Script
# This script runs the TinyLink application (assumes setup is complete)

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
echo "║              TinyLink - Run Script                       ║"
echo "╚══════════════════════════════════════════════════════════╝"
echo ""

# Get the script directory
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "$SCRIPT_DIR"

# Step 1: Check if node_modules exists
if [ ! -d "node_modules" ]; then
    print_warning "Dependencies not installed. Installing..."
    npm install
    print_success "Dependencies installed"
fi

# Step 2: Check if .env.local exists
if [ ! -f ".env.local" ]; then
    print_error ".env.local file not found!"
    print_info "Please run ./setup.sh first to set up the project"
    exit 1
fi

# Step 3: Check PostgreSQL connection
print_info "Checking PostgreSQL connection..."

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

# Find PostgreSQL binaries
PG_BIN=""
if [ -n "$PG_VERSION" ]; then
    if [ -d "/opt/homebrew/opt/$PG_VERSION/bin" ]; then
        PG_BIN="/opt/homebrew/opt/$PG_VERSION/bin"
    elif [ -d "/usr/local/opt/$PG_VERSION/bin" ]; then
        PG_BIN="/usr/local/opt/$PG_VERSION/bin"
    fi
fi

# Check if PostgreSQL is running
if ! pg_isready &> /dev/null; then
    print_warning "PostgreSQL is not running. Starting..."
    
    if [ -n "$PG_VERSION" ]; then
        brew services start "$PG_VERSION" 2>/dev/null || {
            if [ -n "$PG_BIN" ]; then
                PG_DATA=""
                if [ -d "/opt/homebrew/var/$PG_VERSION" ]; then
                    PG_DATA="/opt/homebrew/var/$PG_VERSION"
                elif [ -d "/usr/local/var/$PG_VERSION" ]; then
                    PG_DATA="/usr/local/var/$PG_VERSION"
                fi
                
                if [ -n "$PG_DATA" ]; then
                    "$PG_BIN/pg_ctl" -D "$PG_DATA" start 2>/dev/null || true
                fi
            fi
        }
        
        # Wait for PostgreSQL to be ready
        for i in {1..10}; do
            if pg_isready &> /dev/null; then
                break
            fi
            sleep 1
        done
    fi
    
    if ! pg_isready &> /dev/null; then
        print_error "Failed to start PostgreSQL"
        print_info "Please start PostgreSQL manually: brew services start postgresql@14"
        exit 1
    fi
fi

print_success "PostgreSQL is running"

# Step 4: Verify database exists
DB_NAME="tinylink"
if [ -n "$PG_BIN" ]; then
    if ! "$PG_BIN/psql" -d postgres -lqt 2>/dev/null | cut -d \| -f 1 | grep -qw "$DB_NAME"; then
        print_warning "Database '$DB_NAME' not found. Creating..."
        "$PG_BIN/createdb" "$DB_NAME" 2>/dev/null || {
            print_error "Failed to create database"
            print_info "Please run ./setup.sh to set up the database"
            exit 1
        }
        print_success "Database created"
    fi
fi

# Step 5: Check if port 3000 is available
if lsof -Pi :3000 -sTCP:LISTEN -t >/dev/null 2>&1 ; then
    print_warning "Port 3000 is already in use"
    print_info "Killing existing process..."
    lsof -ti:3000 | xargs kill -9 2>/dev/null || true
    sleep 2
fi

# Step 6: Start the development server
echo ""
print_success "Starting TinyLink development server..."
echo ""
print_info "The application will be available at:"
echo "  🌐 Dashboard:    http://localhost:3000"
echo "  🔍 Health Check: http://localhost:3000/healthz"
echo ""
print_warning "Press Ctrl+C to stop the server"
echo ""

# Start the server
npm run dev

