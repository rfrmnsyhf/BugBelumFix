import { NextResponse } from "next/server";
import { createAdminClient } from "@/lib/supabase/admin";

export async function GET() {
  try {
    const supabase = createAdminClient();

    const { error } = await supabase.from("system_settings").select("key").limit(1);

    if (error) {
      const isTableMissing =
        error.code === "42P01" ||
        error.message?.includes("Could not find the table") ||
        error.message?.includes("does not exist");

      if (isTableMissing) {
        return NextResponse.json({
          ok: true,
          database: "reachable",
          migration: "pending",
          message: "Tables not yet created. Run Step 6 migration.",
        });
      }

      return NextResponse.json(
        { ok: false, database: "error", error: error.message },
        { status: 500 },
      );
    }

    return NextResponse.json({
      ok: true,
      database: "reachable",
      migration: "complete",
    });
  } catch (err) {
    return NextResponse.json({
      ok: false,
      database: "unreachable",
      error: err instanceof Error ? err.message : "Unknown error",
    }, { status: 500 });
  }
}
