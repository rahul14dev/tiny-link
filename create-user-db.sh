#!/bin/bash
# Create PostgreSQL user and database using single-user mode

PG_DATA="/opt/homebrew/var/postgresql@14"
PG_BIN="/opt/homebrew/opt/postgresql@14/bin"

# Stop PostgreSQL
brew services stop postgresql@14

# Use single-user mode to create user and database
echo "CREATE ROLE sachinojha WITH LOGIN CREATEDB SUPERUSER;" | $PG_BIN/postgres --single -D $PG_DATA template1
echo "CREATE DATABASE tinylink OWNER sachinojha;" | $PG_BIN/postgres --single -D $PG_DATA template1

# Start PostgreSQL
brew services start postgresql@14

echo "✅ User and database created!"
