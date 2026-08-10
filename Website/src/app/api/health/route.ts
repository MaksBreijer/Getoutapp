export async function GET() {
  const supabaseConfigured = Boolean(
    process.env.NEXT_PUBLIC_SUPABASE_URL &&
      (process.env.NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY ||
        process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY),
  );
  const emailConfigured = Boolean(
    process.env.RESEND_API_KEY && process.env.RESEND_EMAIL_DOMAIN,
  );
  const newsletterConfigured = Boolean(
    process.env.RESEND_NEWSLETTER_SEGMENT_ID &&
      process.env.RESEND_NEWSLETTER_TOPIC_ID,
  );
  const mollieConfigured = Boolean(
    process.env.MOLLIE_API_KEY && process.env.SUPABASE_SECRET_KEY,
  );

  return Response.json({
    status: "ok",
    services: {
      supabase: supabaseConfigured ? "configured" : "waiting_for_credentials",
      email: emailConfigured ? "configured" : "waiting_for_credentials",
      newsletter: newsletterConfigured ? "configured" : "waiting_for_configuration",
      mollie: mollieConfigured ? "configured" : "waiting_for_credentials",
      vercel: process.env.VERCEL ? "deployed" : "local",
    },
  });
}
