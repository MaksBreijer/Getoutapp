export async function GET() {
  const supabaseConfigured = Boolean(
    process.env.NEXT_PUBLIC_SUPABASE_URL &&
      (process.env.NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY ||
        process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY),
  );
  const emailConfigured = Boolean(
    process.env.RESEND_API_KEY && process.env.RESEND_EMAIL_DOMAIN,
  );

  return Response.json({
    status: "ok",
    services: {
      supabase: supabaseConfigured ? "configured" : "waiting_for_credentials",
      email: emailConfigured ? "configured" : "waiting_for_credentials",
      vercel: process.env.VERCEL ? "deployed" : "local",
    },
  });
}
