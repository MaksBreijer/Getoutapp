import { isAdminEmail } from "@/lib/admin-config";
import { createClient } from "@/lib/supabase/server";

export const runtime = "nodejs";

const emailPattern = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

export async function POST(request: Request) {
  let body: { email?: unknown; website?: unknown };

  try {
    body = await request.json();
  } catch {
    return Response.json({ error: "Ongeldige aanvraag." }, { status: 400 });
  }

  if (typeof body.website === "string" && body.website.length > 0) {
    return Response.json({ ok: true });
  }

  if (typeof body.email !== "string") {
    return Response.json({ error: "Vul een geldig e-mailadres in." }, { status: 400 });
  }

  const email = body.email.trim().toLowerCase();

  if (!emailPattern.test(email) || email.length > 254) {
    return Response.json({ error: "Vul een geldig e-mailadres in." }, { status: 400 });
  }

  // Always return the same response so the allowlist cannot be enumerated.
  if (!isAdminEmail(email)) {
    return Response.json({ ok: true });
  }

  const requestUrl = new URL(request.url);
  const publicOrigin =
    process.env.NEXT_PUBLIC_SITE_URL?.replace(/\/$/, "") ?? requestUrl.origin;
  const supabase = await createClient();
  const { error } = await supabase.auth.signInWithOtp({
    email,
    options: {
      shouldCreateUser: true,
      emailRedirectTo: `${publicOrigin}/auth/callback?next=/admin`,
    },
  });

  if (error) {
    console.error("[admin-login] Magic link failed", {
      name: error.name,
      status: error.status,
    });
    if (error.status === 429) {
      return Response.json(
        {
          error:
            "Er zijn te snel meerdere inloglinks aangevraagd. Wacht ongeveer een uur en vraag daarna één nieuwe link aan.",
        },
        { status: 429 },
      );
    }

    return Response.json(
      { error: "De inloglink kon niet worden verstuurd. Probeer het later opnieuw." },
      { status: 502 },
    );
  }

  return Response.json({ ok: true });
}
