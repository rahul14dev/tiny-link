# Setup Script Information

## Overview

The `setup.sh` script provides a complete automated setup for TinyLink on local machines (macOS/Linux).

## What It Does

The script performs the following steps automatically:

1. **Prerequisites Check**

   - Verifies Node.js 18+ is installed
   - Verifies npm is installed
   - Checks for PostgreSQL installation

2. **Dependency Installation**

   - Installs npm packages if `node_modules` doesn't exist
   - Installs PostgreSQL via Homebrew if missing

3. **PostgreSQL Setup**

   - Detects PostgreSQL version (14, 15, 16, or default)
   - Starts PostgreSQL service
   - Creates database user (current macOS username)
   - Creates `tinylink` database
   - Creates database schema (links table with indexes)

4. **Environment Configuration**

   - Creates `.env.local` file
   - Sets `DATABASE_URL` with correct connection string

5. **Server Startup**
   - Starts Next.js development server
   - Displays access URLs

## Usage

```bash
# Make executable (if needed)
chmod +x setup.sh

# Run the script
./setup.sh
```

## Features

- ✅ **Idempotent**: Safe to run multiple times
- ✅ **Color-coded output**: Easy to see what's happening
- ✅ **Error handling**: Exits gracefully on errors
- ✅ **Auto-detection**: Finds PostgreSQL installation automatically
- ✅ **Cross-version support**: Works with PostgreSQL 14, 15, 16

## Requirements

- macOS or Linux
- Homebrew (for PostgreSQL installation if needed)
- Internet connection (for npm install)

## Troubleshooting

### Script fails with "Permission denied"

```bash
chmod +x setup.sh
```

### PostgreSQL not found

The script will try to install it via Homebrew. If that fails:

1. Install Homebrew: https://brew.sh
2. Or install PostgreSQL manually: https://www.postgresql.org/download/

### Port 3000 already in use

```bash
# Kill existing process
lsof -ti:3000 | xargs kill -9

# Or modify the script to use a different port
```

### Database connection errors

1. Check PostgreSQL is running: `pg_isready`
2. Verify `.env.local` has correct `DATABASE_URL`
3. Check database exists: `psql -l | grep tinylink`

## Manual Override

If you need to set up manually:

1. See `LOCAL_SETUP.md` for step-by-step instructions
2. See `LOCAL_DB_SETUP.md` for database-specific setup

## Script Location

The script is located at the root of the project:

```
tinylink/
├── setup.sh          # Main setup script
├── QUICK_START.md    # Quick start guide
└── ...
```

## Customization

To modify the script:

- Database name: Change `DB_NAME="tinylink"` variable
- Port: Modify `npm run dev` command or add `PORT=3001`
- PostgreSQL version: Script auto-detects, but you can hardcode if needed

## Next Steps

After running the script:

1. Open http://localhost:3000 in your browser
2. Start creating short links!
3. Check http://localhost:3000/healthz for system status

## Support

If you encounter issues:

1. Check the error messages (they're color-coded)
2. Review the troubleshooting section above
3. Check the detailed setup guides in `LOCAL_SETUP.md`
