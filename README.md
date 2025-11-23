# TinyLink - URL Shortener

A full-featured URL shortener application similar to bit.ly, built with Next.js, TypeScript, and PostgreSQL.

## Features

- ✅ Create short links with optional custom codes
- ✅ URL validation before saving
- ✅ Global uniqueness for custom codes
- ✅ HTTP 302 redirects with click tracking
- ✅ Dashboard with all links, search, and filtering
- ✅ Individual link statistics page
- ✅ Delete links functionality
- ✅ Health check endpoint
- ✅ Clean, responsive UI with proper error states
- ✅ Form validation and user feedback

## Tech Stack

- **Framework**: Next.js 16 (App Router)
- **Language**: TypeScript
- **Styling**: Tailwind CSS
- **Database**: PostgreSQL (Neon)
- **Hosting**: Vercel (recommended)

## Quick Start (Local Development)

### First Time Setup

**One-command setup for local development:**

```bash
./setup.sh
```

This script automatically:

- ✅ Checks and installs dependencies (Node.js, PostgreSQL)
- ✅ Sets up PostgreSQL database
- ✅ Creates database schema
- ✅ Configures environment variables
- ✅ Starts the development server

### Running the Project

**After initial setup, use:**

```bash
./run.sh
# or
./start.sh
```

These scripts check dependencies, start PostgreSQL (if needed), and start the development server.

See [QUICK_START.md](./QUICK_START.md) and [RUN_SCRIPTS.md](./RUN_SCRIPTS.md) for details.

## Setup Instructions

### Option 1: Automated Setup (Recommended)

Run the setup script:

```bash
chmod +x setup.sh
./setup.sh
```

### Option 2: Manual Setup

#### 1. Clone and Install

```bash
git clone <your-repo-url>
cd tinylink
npm install
```

#### 2. Database Setup

**For Local Development:**

- The setup script handles this automatically
- Or see [LOCAL_DB_SETUP.md](./LOCAL_DB_SETUP.md) for manual setup

**For Production (Neon):**

1. Create a free PostgreSQL database on [Neon](https://neon.tech)
2. Copy your connection string
3. Create a `.env.local` file:

```env
DATABASE_URL=your_neon_connection_string_here
```

The database schema will be automatically created on first run.

#### 3. Run Development Server

```bash
npm run dev
```

Open [http://localhost:3000](http://localhost:3000) to see the application.

### 4. Build for Production

```bash
npm run build
npm start
```

## Deployment

### Deploy to Vercel

1. Push your code to GitHub
2. Import your repository on [Vercel](https://vercel.com)
3. Add your `DATABASE_URL` environment variable in Vercel settings
4. Deploy!

The application will automatically:

- Initialize the database schema
- Handle routing and redirects
- Serve the API endpoints

## API Endpoints

### Create Link

```
POST /api/links
Body: { "url": "https://example.com", "code": "optional" }
Returns: 201 with link data, or 409 if code exists
```

### List All Links

```
GET /api/links
Returns: Array of all links
```

### Get Link Stats

```
GET /api/links/:code
Returns: Link data with stats, or 404 if not found
```

### Delete Link

```
DELETE /api/links/:code
Returns: Success message, or 404 if not found
```

### Health Check

```
GET /healthz
Returns: { "ok": true, "version": "1.0" }
```

## Routes

- `/` - Dashboard (list, add, delete links)
- `/code/:code` - Statistics page for a specific link
- `/:code` - Redirect endpoint (302 redirect)
- `/healthz` - Health check endpoint

## Code Format

Short codes must follow the pattern: `[A-Za-z0-9]{6,8}` (6-8 alphanumeric characters)

## Testing

The application follows strict URL conventions for automated testing:

- All endpoints match the specified paths exactly
- Health check returns 200 with `{ "ok": true, "version": "1.0" }`
- Duplicate codes return 409
- Deleted links return 404
- Redirects increment click count

## Project Structure

```
tinylink/
├── app/
│   ├── api/
│   │   ├── links/
│   │   │   ├── route.ts          # POST, GET /api/links
│   │   │   └── [code]/
│   │   │       └── route.ts      # GET, DELETE /api/links/:code
│   │   └── healthz/
│   │       └── route.ts          # GET /healthz
│   ├── code/
│   │   └── [code]/
│   │       └── page.tsx          # Stats page
│   ├── [code]/
│   │   └── route.ts              # Redirect handler
│   ├── layout.tsx                # Root layout
│   └── page.tsx                  # Dashboard
├── lib/
│   ├── db.ts                     # Database connection & schema
│   └── utils.ts                  # Utility functions
└── .env.example                  # Environment variables template
```

## Environment Variables

See `.env.example` for required environment variables:

- `DATABASE_URL` - PostgreSQL connection string (required)
- `BASE_URL` - Base URL for the application (optional)

## License

MIT
