import { NextResponse } from 'next/server';
import pool from '@/lib/db';

// GET /healthz - Health check endpoint
export async function GET() {
  const startTime = process.uptime();
  
  // Check database connection
  let dbStatus = 'ok';
  try {
    await pool.query('SELECT 1');
  } catch {
    dbStatus = 'error';
  }

  return NextResponse.json({
    ok: true,
    version: '1.0',
    uptime: Math.floor(startTime),
    database: dbStatus,
    timestamp: new Date().toISOString(),
  });
}

