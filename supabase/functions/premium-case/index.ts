import { createClient } from "npm:@supabase/supabase-js@2.120.1";

function json(data: unknown, status = 200, extraHeaders: Record<string, string> = {}) {
  return new Response(JSON.stringify(data), {
    status,
    headers: {
      ...extraHeaders,
      "Content-Type": "application/json",
      "Cache-Control": "no-store",
      "Vary": "Origin",
    },
  });
}

function getSecretKey(): string {
  const raw = Deno.env.get("SUPABASE_SECRET_KEYS");
  if (!raw) throw new Error("Supabase server key is not configured");
  const parsed = JSON.parse(raw);
  if (!parsed.default) throw new Error("Default Supabase server key is missing");
  return parsed.default as string;
}

function corsHeaders(origin: string | null): Record<string, string> {
  const allowed = new Set([
    "https://ernetochale.github.io",
    "http://localhost:5173",
    "http://127.0.0.1:5173",
  ]);
  const headers: Record<string, string> = {
    "Access-Control-Allow-Methods": "POST, OPTIONS",
    "Access-Control-Allow-Headers": "authorization, apikey, content-type, x-client-info",
    "Access-Control-Max-Age": "86400",
    "Vary": "Origin",
  };
  if (origin && allowed.has(origin)) headers["Access-Control-Allow-Origin"] = origin;
  return headers;
}

Deno.serve(async (req: Request) => {
  const origin = req.headers.get("origin");
  const cors = corsHeaders(origin);

  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return json({ error: "method_not_allowed" }, 405, cors);
  if (origin && !cors["Access-Control-Allow-Origin"]) return json({ error: "origin_not_allowed" }, 403);

  try {
    const supabaseUrl = Deno.env.get("SUPABASE_URL");
    if (!supabaseUrl) throw new Error("Supabase URL is missing");

    const authHeader = req.headers.get("authorization") || "";
    const token = authHeader.startsWith("Bearer ") ? authHeader.slice(7) : "";
    if (!token) return json({ error: "authentication_required" }, 401, cors);

    const server = createClient(supabaseUrl, getSecretKey(), {
      auth: { persistSession: false, autoRefreshToken: false },
    });
    const { data: userData, error: userError } = await server.auth.getUser(token);
    if (userError || !userData.user) return json({ error: "invalid_session" }, 401, cors);
    const userId = userData.user.id;

    const raw = await req.text();
    if (raw.length > 8192) return json({ error: "payload_too_large" }, 413, cors);
    let input: { action?: string; case_key?: string };
    try { input = JSON.parse(raw); } catch { return json({ error: "invalid_json" }, 400, cors); }

    if (input.action === "catalog") {
      const { data, error } = await server
        .from("case_catalog")
        .select("case_key,title,specialty,difficulty")
        .eq("is_published", true)
        .eq("access_tier", "premium")
        .order("title");
      if (error) throw new Error("Could not load premium catalog");
      return new Response(JSON.stringify({ cases: data || [] }), { status: 200, headers: { ...cors, "Content-Type": "application/json", "Cache-Control": "no-store" } });
    }

    if (input.action !== "content" || typeof input.case_key !== "string" || input.case_key.length > 180) {
      return new Response(JSON.stringify({ error: "invalid_request" }), { status: 400, headers: { ...cors, "Content-Type": "application/json", "Cache-Control": "no-store" } });
    }

    const { data: item, error: itemError } = await server
      .from("case_catalog")
      .select("case_key,content_path,is_published,access_tier")
      .eq("case_key", input.case_key)
      .eq("is_published", true)
      .eq("access_tier", "premium")
      .maybeSingle();
    if (itemError) throw new Error("Could not inspect premium case");
    if (!item) return new Response(JSON.stringify({ error: "case_not_found" }), { status: 404, headers: { ...cors, "Content-Type": "application/json", "Cache-Control": "no-store" } });

    const [{ data: profile }, { data: entitlement }, { data: subscriptions }] = await Promise.all([
      server.from("profiles").select("is_admin").eq("id", userId).maybeSingle(),
      server.from("case_entitlements").select("id").eq("user_id", userId).eq("case_key", item.case_key).maybeSingle(),
      server.from("subscriptions").select("status,ends_at").eq("user_id", userId).in("status", ["active", "cancelled"]).order("ends_at", { ascending: false }).limit(10),
    ]);

    const now = Date.now();
    const subscribed = (subscriptions || []).some((s: { status: string; ends_at: string | null }) =>
      !!s.ends_at && new Date(s.ends_at).getTime() > now && ["active", "cancelled"].includes(s.status)
    );
    if (!profile?.is_admin && !entitlement && !subscribed) {
      return new Response(JSON.stringify({ error: "premium_access_required" }), { status: 403, headers: { ...cors, "Content-Type": "application/json", "Cache-Control": "no-store" } });
    }

    const path = String(item.content_path || "");
    if (!path || path.startsWith("/") || path.split("/").some((part: string) => !part || part === "." || part === "..")) {
      throw new Error("Premium case storage path is invalid");
    }

    const { data: file, error: fileError } = await server.storage.from("premium-cases").download(path);
    if (fileError || !file) throw new Error("Premium case content is unavailable");
    let content: unknown;
    try { content = JSON.parse(await file.text()); } catch { throw new Error("Premium case content is not valid JSON"); }

    return new Response(JSON.stringify({ case: content }), {
      status: 200,
      headers: { ...cors, "Content-Type": "application/json", "Cache-Control": "no-store" },
    });
  } catch (error) {
    console.error("premium-case error:", error instanceof Error ? error.message : "unknown");
    return new Response(JSON.stringify({ error: "premium_case_unavailable" }), {
      status: 500,
      headers: { ...cors, "Content-Type": "application/json", "Cache-Control": "no-store" },
    });
  }
});
