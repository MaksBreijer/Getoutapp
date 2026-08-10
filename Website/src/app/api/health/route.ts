export async function GET() {
  const supabaseConfigured = Boolean(
    process.env.NEXT_PUBLIC_SUPABASE_URL &&
      (process.env.NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY ||
        process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY),
  );

  return Response.json({
    status: "ok",
    services: {
      supabase: supabaseConfigured ? "configured" : "waiting_for_credentials",
      vercel: process.env.VERCEL ? "deployed" : "local",
    },
  });
}
