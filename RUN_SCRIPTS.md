# Run Scripts Guide

TinyLink provides several scripts to run the project:

## Available Scripts

### 1. `setup.sh` - Complete Setup & Run

**First-time setup or full reset**

```bash
./setup.sh
```

This script:

- ✅ Checks and installs all prerequisites
- ✅ Sets up PostgreSQL (creates user, database, schema)
- ✅ Configures environment variables
- ✅ Starts the development server

**Use this when:**

- Setting up for the first time
- After cloning the repository
- When you need to reset everything

### 2. `run.sh` - Run Project (Recommended)

**Daily use - runs the project**

```bash
./run.sh
```

This script:

- ✅ Checks if dependencies are installed
- ✅ Verifies PostgreSQL is running (starts if needed)
- ✅ Checks database exists
- ✅ Starts the development server

**Use this when:**

- Project is already set up
- You just want to start the server
- Daily development work

### 3. `start.sh` - Quick Start Alias

**Same as run.sh, shorter name**

```bash
./start.sh
```

This is just an alias for `run.sh` - use whichever you prefer!

### 4. `npm run dev` - Direct Start

**If everything is already running**

```bash
npm run dev
```

Use this if:

- PostgreSQL is already running
- Database is set up
- You just want to start Next.js

## Quick Reference

| Scenario             | Command                      |
| -------------------- | ---------------------------- |
| First time setup     | `./setup.sh`                 |
| Daily development    | `./run.sh` or `./start.sh`   |
| Just start Next.js   | `npm run dev`                |
| Build for production | `npm run build && npm start` |

## What Each Script Does

### setup.sh

```
1. Check Node.js & npm
2. Install npm dependencies
3. Install PostgreSQL (if needed)
4. Start PostgreSQL service
5. Create database user
6. Create database
7. Create schema
8. Configure .env.local
9. Start dev server
```

### run.sh

```
1. Check dependencies installed
2. Check .env.local exists
3. Check PostgreSQL running (start if needed)
4. Check database exists
5. Check port 3000 available
6. Start dev server
```

## Troubleshooting

### "Permission denied"

```bash
chmod +x setup.sh run.sh start.sh
```

### "Port 3000 already in use"

The `run.sh` script automatically kills processes on port 3000. If it doesn't work:

```bash
lsof -ti:3000 | xargs kill -9
```

### "PostgreSQL not running"

The `run.sh` script tries to start it automatically. If it fails:

```bash
brew services start postgresql@14
```

### "Database not found"

Run the setup script:

```bash
./setup.sh
```

## Workflow Examples

### First Time

```bash
git clone <repo>
cd tinylink
./setup.sh
```

### Daily Development

```bash
cd tinylink
./run.sh
```

### After System Restart

```bash
cd tinylink
./run.sh  # Will start PostgreSQL automatically
```

## Script Comparison

| Feature          | setup.sh | run.sh          | npm run dev |
| ---------------- | -------- | --------------- | ----------- |
| Install deps     | ✅       | ✅ (if missing) | ❌          |
| Setup PostgreSQL | ✅       | ❌              | ❌          |
| Create database  | ✅       | ✅ (if missing) | ❌          |
| Start PostgreSQL | ✅       | ✅              | ❌          |
| Start server     | ✅       | ✅              | ✅          |

## Tips

- **Use `setup.sh` once** - for initial setup
- **Use `run.sh` daily** - for regular development
- **Use `npm run dev`** - if you know everything is ready

All scripts are idempotent - safe to run multiple times!
