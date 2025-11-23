#!/bin/bash
# Fix PostgreSQL user and create database

PG_DATA="/opt/homebrew/var/postgresql@14"
PG_BIN="/opt/homebrew/opt/postgresql@14/bin"

# Stop PostgreSQL
brew services stop postgresql@14

# Update pg_hba.conf to trust local connections temporarily
sed -i.bak 's/local.*all.*all.*peer/local   all             all                                     trust/' $PG_DATA/pg_hba.conf
sed -i.bak 's/host.*all.*all.*127.0.0.1\/32.*scram-sha-256/host    all             all             127.0.0.1\/32            trust/' $PG_DATA/pg_hba.conf

# Start PostgreSQL
brew services start postgresql@14
sleep 3

# Create user and database
$PG_BIN/psql -d postgres -c "CREATE USER sachinojha WITH CREATEDB SUPERUSER;" 2>/dev/null || echo "User may exist"
$PG_BIN/psql -d postgres -c "CREATE DATABASE tinylink OWNER sachinojha;" 2>/dev/null || echo "Database may exist"

# Restore pg_hba.conf
mv $PG_DATA/pg_hba.conf.bak $PG_DATA/pg_hba.conf 2>/dev/null || true

# Restart
brew services restart postgresql@14

echo "✅ Setup complete!"
