# Local Setup Guide - TinyLink

Follow these steps to run TinyLink on your local machine.

## Prerequisites

- Node.js 18+ installed ([Download](https://nodejs.org/))
- npm (comes with Node.js)
- A PostgreSQL database (we'll use Neon's free tier)

## Step-by-Step Instructions

### Step 1: Install Dependencies

```bash
cd tinylink
npm install
```

This will install all required packages including Next.js, React, PostgreSQL client, and Tailwind CSS.

### Step 2: Set Up Database (Neon Postgres)

1. **Create a Neon Account:**

   - Go to [https://neon.tech](https://neon.tech)
   - Sign up for a free account (no credit card required)

2. **Create a New Project:**

   - Click "Create Project"
   - Choose a project name (e.g., "tinylink")
   - Select a region closest to you
   - Click "Create Project"

3. **Get Your Connection String:**
   - After project creation, you'll see a connection string that looks like:
     ```
     postgresql://username:password@ep-xxx-xxx.region.aws.neon.tech/dbname?sslmode=require
     ```
   - Click "Copy" to copy the full connection string
   - **Important:** Save this connection string - you'll need it in the next step

### Step 3: Configure Environment Variables

1. **Create `.env.local` file:**

   ```bash
   cp .env.example .env.local
   ```

2. **Edit `.env.local` and add your database URL:**

   ```env
   DATABASE_URL=postgresql://username:password@ep-xxx-xxx.region.aws.neon.tech/dbname?sslmode=require
   ```

   Replace the connection string with the one you copied from Neon.

   **Note:** You can also use a local PostgreSQL database if you have one installed:

   ```env
   DATABASE_URL=postgresql://localhost:5432/tinylink
   ```

### Step 4: Start the Development Server

```bash
npm run dev
```

You should see output like:

```
▲ Next.js 16.0.3
- Local:        http://localhost:3000
- Ready in 2.3s
```

### Step 5: Open in Browser

Open your browser and navigate to:

- **Dashboard:** http://localhost:3000
- **Health Check:** http://localhost:3000/healthz

### Step 6: Test the Application

1. **Create a Short Link:**

   - On the dashboard, enter a URL (e.g., `https://google.com`)
   - Optionally add a custom code (6-8 alphanumeric characters)
   - Click "Create Link"

2. **Test Redirect:**

   - Copy the generated short code
   - Visit `http://localhost:3000/YOUR_CODE`
   - You should be redirected to the original URL

3. **View Statistics:**

   - Click "View Stats" next to any link
   - See click count, creation date, and last clicked time

4. **Delete a Link:**
   - Click "Delete" next to any link
   - Confirm deletion
   - The link will no longer redirect (returns 404)

## Troubleshooting

### Database Connection Error

**Problem:** Health check shows `"database": "error"`

**Solutions:**

- Verify your `DATABASE_URL` in `.env.local` is correct
- Check that your Neon database is active (not paused)
- Ensure the connection string includes `?sslmode=require`
- Try regenerating the connection string in Neon dashboard

### Port Already in Use

**Problem:** `Error: listen EADDRINUSE: address already in use :::3000`

**Solutions:**

- Kill the process using port 3000:

  ```bash
  # On macOS/Linux:
  lsof -ti:3000 | xargs kill -9

  # Or use a different port:
  PORT=3001 npm run dev
  ```

### Module Not Found Errors

**Problem:** `Cannot find module` errors

**Solution:**

```bash
rm -rf node_modules package-lock.json
npm install
```

### Database Schema Not Created

**Problem:** Tables don't exist

**Solution:**

- The schema is auto-created on first run
- If it doesn't work, check the server logs for errors
- You can manually run the SQL from `lib/db.ts` in your Neon SQL editor

## Development Commands

```bash
# Start development server
npm run dev

# Build for production
npm run build

# Start production server
npm start

# Run linter
npm run lint
```

## Next Steps

Once running locally, you can:

- Test all features
- Make code changes (hot reload enabled)
- Prepare for deployment to Vercel/Render/Railway

For deployment instructions, see `DEPLOYMENT.md`
