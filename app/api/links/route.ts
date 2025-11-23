import { NextRequest, NextResponse } from "next/server";
import pool from "@/lib/db";
import { generateShortCode, isValidUrl, isValidCode } from "@/lib/utils";

// POST /api/links - Create a new link
export async function POST(request: NextRequest) {
  try {
    const body = await request.json();
    const { url, code: customCode } = body;

    // Validate URL
    if (!url || !isValidUrl(url)) {
      return NextResponse.json(
        { error: "Invalid URL. Must be a valid http:// or https:// URL." },
        { status: 400 }
      );
    }

    // Generate or validate code
    let code: string;
    if (customCode) {
      if (!isValidCode(customCode)) {
        return NextResponse.json(
          { error: "Invalid code. Must be 6-8 alphanumeric characters." },
          { status: 400 }
        );
      }
      code = customCode;
    } else {
      code = generateShortCode(6);
    }

    // Check if code already exists
    const checkResult = await pool.query(
      "SELECT id FROM links WHERE code = $1",
      [code]
    );

    if (checkResult.rows.length > 0) {
      return NextResponse.json(
        { error: "Code already exists" },
        { status: 409 }
      );
    }

    // Insert new link
    const result = await pool.query(
      "INSERT INTO links (code, target_url) VALUES ($1, $2) RETURNING *",
      [code, url]
    );

    return NextResponse.json(result.rows[0], { status: 201 });
  } catch (error) {
    console.error("Error creating link:", error);
    if (
      error &&
      typeof error === "object" &&
      "code" in error &&
      error.code === "23505"
    ) {
      // Unique constraint violation
      return NextResponse.json(
        { error: "Code already exists" },
        { status: 409 }
      );
    }
    return NextResponse.json(
      { error: "Internal server error" },
      { status: 500 }
    );
  }
}

// GET /api/links - List all links
export async function GET() {
  try {
    const result = await pool.query(
      "SELECT * FROM links ORDER BY created_at DESC"
    );
    return NextResponse.json(result.rows);
  } catch (error) {
    console.error("Error fetching links:", error);
    return NextResponse.json(
      { error: "Internal server error" },
      { status: 500 }
    );
  }
}
