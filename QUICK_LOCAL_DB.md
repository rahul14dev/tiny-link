# Quick Local Database Setup

PostgreSQL is running but needs a user. Follow these steps:

## Option 1: Initialize PostgreSQL (Recommended)

If this is a fresh PostgreSQL installation, you may need to initialize it:

```bash
# Initialize PostgreSQL data directory (if needed)
initdb /opt/homebrew/var/postgresql@14

# Or for default PostgreSQL
initdb /opt/homebrew/var/postgresql
```

Then restart:

```bash
brew services restart postgresql@14
```

## Option 2: Create User and Database Manually

Connect to PostgreSQL using the default superuser (usually your macOS username or 'postgres'):

```bash
# Try connecting as your username
psql -d postgres

# If that works, run these SQL commands:
CREATE USER sachinojha WITH CREATEDB PASSWORD 'your_password';
CREATE DATABASE tinylink OWNER sachinojha;
\q
```

## Option 3: Use Default User (Easiest)

If you can connect without specifying a user, create the database directly:

```bash
# Try this (may work if PostgreSQL trusts local connections)
psql -d postgres -c "CREATE DATABASE tinylink;"
```

Then use this connection string in `.env.local`:

```env
DATABASE_URL=postgresql://localhost:5432/tinylink
```

## Option 4: Use Docker (Alternative)

If local setup is complex, use Docker:

```bash
docker run --name tinylink-db \
  -e POSTGRES_PASSWORD=postgres \
  -e POSTGRES_DB=tinylink \
  -p 5432:5432 \
  -d postgres:14
```

Then use:

```env
DATABASE_URL=postgresql://postgres:postgres@localhost:5432/tinylink
```

## After Database is Created

1. Create `.env.local`:

   ```bash
   cd tinylink
   cp .env.example .env.local
   ```

2. Add the connection string to `.env.local`:

   ```env
   DATABASE_URL=postgresql://sachinojha@localhost:5432/tinylink
   # OR if no password:
   DATABASE_URL=postgresql://localhost:5432/tinylink
   # OR with password:
   DATABASE_URL=postgresql://sachinojha:password@localhost:5432/tinylink
   ```

3. Test connection:

   ```bash
   psql tinylink -c "SELECT 1;"
   ```

4. Start the app - schema will auto-create:
   ```bash
   npm run dev
   ```

## Check PostgreSQL Setup

To see what users exist:

```bash
psql -d postgres -c "\du"
```

To see what databases exist:

```bash
psql -d postgres -c "\l"
```
