# Deployment Guide

## Quick Start

### 1. Database Setup (Neon)

1. Go to [neon.tech](https://neon.tech) and create a free account
2. Create a new project
3. Copy your connection string (it will look like: `postgresql://user:password@host/database?sslmode=require`)
4. Save it for the next step

### 2. Deploy to Vercel

1. Push your code to GitHub:

   ```bash
   git init
   git add .
   git commit -m "Initial commit"
   git remote add origin <your-github-repo-url>
   git push -u origin main
   ```

2. Go to [vercel.com](https://vercel.com) and sign in with GitHub

3. Click "Add New Project" and import your repository

4. Add environment variable:

   - Name: `DATABASE_URL`
   - Value: Your Neon connection string from step 1

5. Click "Deploy"

6. Your app will be live at `https://your-project.vercel.app`

### 3. Verify Deployment

1. Visit `https://your-project.vercel.app/healthz` - should return `{"ok": true, ...}`
2. Visit `https://your-project.vercel.app` - should show the dashboard
3. Create a test link and verify it redirects correctly

## Alternative: Deploy to Render

1. Create a new Web Service on [render.com](https://render.com)
2. Connect your GitHub repository
3. Build command: `npm install && npm run build`
4. Start command: `npm start`
5. Add `DATABASE_URL` environment variable
6. Deploy!

## Alternative: Deploy to Railway

1. Create a new project on [railway.app](https://railway.app)
2. Deploy from GitHub
3. Add `DATABASE_URL` environment variable
4. Railway will automatically detect Next.js and deploy

## Environment Variables

Required:

- `DATABASE_URL` - PostgreSQL connection string

Optional:

- `BASE_URL` - Base URL for your application (defaults to current origin)

## Database Schema

The database schema is automatically created on first run. The `initDatabase()` function creates:

- `links` table with columns:
  - `id` (SERIAL PRIMARY KEY)
  - `code` (VARCHAR(8) UNIQUE)
  - `target_url` (TEXT)
  - `click_count` (INTEGER, default 0)
  - `last_clicked_at` (TIMESTAMP)
  - `created_at` (TIMESTAMP)

## Troubleshooting

### Database Connection Issues

- Ensure your `DATABASE_URL` is correct
- Check that your Neon database allows connections from Vercel's IPs
- Verify SSL mode is set correctly (`?sslmode=require`)

### Build Errors

- Make sure all dependencies are in `package.json`
- Check that TypeScript compiles: `npm run build`

### Redirect Not Working

- Verify the route `/[code]` is not conflicting with other routes
- Check that the code exists in the database
- Ensure the redirect returns status 302
