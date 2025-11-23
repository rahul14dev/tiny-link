import { NextRequest, NextResponse } from "next/server";
import pool from "@/lib/db";

// GET /:code - Redirect to target URL and increment click count
export async function GET(
  request: NextRequest,
  { params }: { params: Promise<{ code: string }> }
) {
  try {
    const { code } = await params;

    // Don't redirect reserved paths
    const reservedPaths = ["api", "code", "healthz", "favicon.ico"];
    if (reservedPaths.includes(code.toLowerCase())) {
      return NextResponse.json({ error: "Link not found" }, { status: 404 });
    }
    const result = await pool.query(
      "SELECT target_url FROM links WHERE code = $1",
      [code]
    );

    if (result.rows.length === 0) {
      return NextResponse.json({ error: "Link not found" }, { status: 404 });
    }

    const targetUrl = result.rows[0].target_url;

    // Update click count and last clicked time
    await pool.query(
      "UPDATE links SET click_count = click_count + 1, last_clicked_at = CURRENT_TIMESTAMP WHERE code = $1",
      [code]
    );

    // Perform 302 redirect
    return NextResponse.redirect(targetUrl, { status: 302 });
  } catch (error) {
    console.error("Error redirecting:", error);
    return NextResponse.json(
      { error: "Internal server error" },
      { status: 500 }
    );
  }
}
