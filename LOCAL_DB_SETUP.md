# Local PostgreSQL Database Setup

This guide will help you set up a local PostgreSQL database for TinyLink.

## Quick Setup

### Step 1: Start PostgreSQL Service

```bash
# Try PostgreSQL 14 first (if you have it)
brew services start postgresql@14

# Or try the default PostgreSQL
brew services start postgresql

# Or PostgreSQL 15/16/17
brew services start postgresql@15
```

### Step 2: Verify PostgreSQL is Running

```bash
pg_isready
```

You should see: `accepting connections`

### Step 3: Create Database

Run the setup script:

```bash
cd tinylink
./setup-local-db.sh
```

Or manually:

```bash
createdb tinylink
```

### Step 4: Configure Environment

Create or edit `.env.local`:

```bash
cp .env.example .env.local
```

Add this line to `.env.local`:

```env
DATABASE_URL=postgresql://your_username@localhost:5432/tinylink
```

Replace `your_username` with your macOS username (run `whoami` to find it).

**Example:**

```env
DATABASE_URL=postgresql://sachinojha@localhost:5432/tinylink
```

### Step 5: Test Connection

```bash
psql tinylink -c "SELECT version();"
```

## Manual Setup (Alternative)

If the script doesn't work, follow these steps:

### 1. Start PostgreSQL

```bash
brew services start postgresql@14
# or
brew services start postgresql
```

### 2. Create Database

```bash
createdb tinylink
```

### 3. Verify Database

```bash
psql -l | grep tinylink
```

### 4. Create .env.local

```bash
cd tinylink
cp .env.example .env.local
```

### 5. Add Database URL

Edit `.env.local` and add:

```env
DATABASE_URL=postgresql://$(whoami)@localhost:5432/tinylink
```

Or manually:

```env
DATABASE_URL=postgresql://your_username@localhost:5432/tinylink
```

## Troubleshooting

### PostgreSQL Not Starting

```bash
# Check status
brew services list

# Restart
brew services restart postgresql@14

# Check logs
tail -f ~/Library/Logs/Homebrew/postgresql@14.log
```

### Database Already Exists

If you get "database already exists" error, that's fine! The database is ready to use.

### Permission Denied

If you get permission errors:

```bash
# Check your username
whoami

# Try with explicit user
createdb -U $(whoami) tinylink
```

### Connection Refused

Make sure PostgreSQL is running:

```bash
pg_isready
brew services list | grep postgresql
```

## Verify Setup

After setup, test the connection:

```bash
# Test database connection
psql tinylink -c "SELECT 1;"

# Check health endpoint (after starting the app)
curl http://localhost:3000/healthz
```

The health check should show `"database": "ok"` instead of `"database": "error"`.

## Next Steps

Once the database is set up:

1. Start the Next.js dev server: `npm run dev`
2. The database schema will be automatically created on first run
3. Visit http://localhost:3000 to use the app

## Reset Database (if needed)

To start fresh:

```bash
dropdb tinylink
createdb tinylink
```

Then restart your Next.js app - the schema will be recreated automatically.
