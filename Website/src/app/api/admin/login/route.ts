import { isAdminEmail } from "@/lib/admin-config";
import { createClient } from "@/lib/supabase/server";

export const runtime = "nodejs";

const emailPattern = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

export async function POST(request: Request) {
  let body: { email?: unknown; password?: unknown; website?: unknown };

  try {
    body = await request.json();
  } catch {
    return Response.json({ error: "Ongeldige aanvraag." }, { status: 400 });
  }

  if (typeof body.website === "string" && body.website.length > 0) {
    return Response.json({ ok: true });
  }

  if (typeof body.email !== "string" || typeof body.password !== "string") {
    return Response.json(
      { error: "Vul je e-mailadres en wachtwoord in." },
      { status: 400 },
    );
  }

  const email = body.email.trim().toLowerCase();
  const password = body.password;

  if (
    !emailPattern.test(email) ||
    email.length > 254 ||
    password.length < 8 ||
    password.length > 128
  ) {
    return Response.json(
      { error: "Het e-mailadres of wachtwoord klopt niet." },
      { status: 401 },
    );
  }

  // Use the same response for unknown addresses and wrong passwords so the
  // allowlist cannot be discovered through this endpoint.
  if (!isAdminEmail(email)) {
    return Response.json(
      { error: "Het e-mailadres of wachtwoord klopt niet." },
      { status: 401 },
    );
  }

  const supabase = await createClient();
  const { error } = await supabase.auth.signInWithPassword({
    email,
    password,
  });

  if (error) {
    console.error("[admin-login] Password login failed", {
      name: error.name,
      status: error.status,
    });
    if (error.status === 429) {
      return Response.json(
        {
          error: "Er zijn te veel inlogpogingen. Wacht even en probeer opnieuw.",
        },
        { status: 429 },
      );
    }

    return Response.json(
      { error: "Het e-mailadres of wachtwoord klopt niet." },
      { status: 401 },
    );
  }

  return Response.json({ ok: true });
}
