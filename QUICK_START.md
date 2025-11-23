# Quick Start Guide

## One-Command Setup

Run this single command to set up and start TinyLink on your local machine:

```bash
./setup.sh
```

That's it! The script will:

- ✅ Check and install dependencies
- ✅ Set up PostgreSQL (if needed)
- ✅ Create the database and schema
- ✅ Configure environment variables
- ✅ Start the development server

## What the Script Does

1. **Checks Prerequisites**

   - Node.js 18+ (installs if missing)
   - npm (comes with Node.js)
   - PostgreSQL (installs via Homebrew if missing)

2. **Installs Dependencies**

   - Runs `npm install` to get all packages

3. **Sets Up PostgreSQL**

   - Starts PostgreSQL service
   - Creates database user (your macOS username)
   - Creates `tinylink` database
   - Creates database schema (links table)

4. **Configures Environment**

   - Creates `.env.local` with database connection string

5. **Starts Server**
   - Runs `npm run dev`
   - Opens at http://localhost:3000

## Manual Setup (Alternative)

If you prefer to set up manually, see `LOCAL_SETUP.md` for detailed instructions.

## Troubleshooting

### Permission Denied

```bash
chmod +x setup.sh
```

### PostgreSQL Issues

If PostgreSQL setup fails:

1. Make sure Homebrew is installed: `brew --version`
2. Try manually: `brew services start postgresql@14`
3. Check logs: `tail -f ~/Library/Logs/Homebrew/postgresql@14.log`

### Port Already in Use

If port 3000 is already in use:

```bash
# Kill the process
lsof -ti:3000 | xargs kill -9

# Or use a different port
PORT=3001 npm run dev
```

### Database Connection Errors

If you see database errors:

1. Verify PostgreSQL is running: `pg_isready`
2. Check `.env.local` has correct `DATABASE_URL`
3. Try recreating database: `dropdb tinylink && createdb tinylink`

## After Setup

Once running, you can:

- Visit http://localhost:3000 to use the dashboard
- Create short links
- View statistics
- Test redirects

## Stopping the Server

Press `Ctrl+C` in the terminal where the server is running.

## Restarting

To restart everything:

```bash
./setup.sh
```

The script is idempotent - it's safe to run multiple times!
