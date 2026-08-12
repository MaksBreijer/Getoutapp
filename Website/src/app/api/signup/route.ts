import { Resend } from "resend";

import { addNewsletterContact } from "@/lib/resend/newsletter";
import { createClient } from "@/lib/supabase/server";

export const runtime = "nodejs";

const notificationRecipients = [
  "mswitkamp@gmail.com",
  "maksbreijer@gmail.com",
] as const;

const emailPattern =
  /^[a-z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?(?:\.[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?)+$/;

function escapeHtml(value: string) {
  return value.replace(
    /[&<>'"]/g,
    (character) =>
      ({
        "&": "&amp;",
        "<": "&lt;",
        ">": "&gt;",
        "'": "&#39;",
        '"': "&quot;",
      })[character] ?? character,
  );
}

export async function POST(request: Request) {
  let isDutch = request.headers.get("accept-language")?.toLowerCase().startsWith("nl") ?? false;
  const message = (english: string, dutch: string) => isDutch ? dutch : english;
  const contentLength = Number(request.headers.get("content-length") ?? 0);

  if (contentLength > 10_000) {
    return Response.json({ error: message("The request is too large.", "De aanvraag is te groot.") }, { status: 413 });
  }

  const apiKey = process.env.RESEND_API_KEY;
  const emailDomain = process.env.RESEND_EMAIL_DOMAIN;

  if (!apiKey || !emailDomain || !/^[a-z0-9.-]+$/i.test(emailDomain)) {
    console.error("[signup] Email delivery is not configured.");
    return Response.json(
      { error: message("Sign-up is temporarily unavailable. Please try again later.", "Aanmelden is tijdelijk niet mogelijk. Probeer het later opnieuw.") },
      { status: 503 },
    );
  }

  let body: { consent?: unknown; email?: unknown; locale?: unknown; website?: unknown };

  try {
    body = await request.json();
  } catch {
    return Response.json({ error: message("Invalid request.", "Ongeldige aanvraag.") }, { status: 400 });
  }

  isDutch = body.locale === "nl";

  // A hidden field catches simple bots without collecting extra visitor data.
  if (typeof body.website === "string" && body.website.length > 0) {
    return Response.json({ ok: true });
  }

  if (typeof body.email !== "string") {
    return Response.json(
      { error: message("Enter a valid email address.", "Vul een geldig e-mailadres in.") },
      { status: 400 },
    );
  }

  const email = body.email.trim().toLowerCase();

  if (email.length > 254 || !emailPattern.test(email)) {
    return Response.json(
      { error: message("Enter a valid email address.", "Vul een geldig e-mailadres in.") },
      { status: 400 },
    );
  }

  if (body.consent !== true) {
    return Response.json(
      { error: message("Confirm that you want to receive GetOut news.", "Bevestig dat je GetOut-nieuws wilt ontvangen.") },
      { status: 400 },
    );
  }

  const supabase = await createClient();
  const { error: databaseError } = await supabase
    .from("waitlist_signups")
    .insert({
      email,
      marketing_consent_at: new Date().toISOString(),
      consent_source: "founding_drop",
    });

  if (databaseError?.code === "23505") {
    const newsletter = await addNewsletterContact(email);
    if (newsletter.error) {
      console.error("[signup] Existing contact could not be synced", {
        name: newsletter.error.name,
      });
    }
    return Response.json({ ok: true });
  }

  if (databaseError) {
    console.error("[signup] Database insert failed", {
      code: databaseError.code,
    });
    return Response.json(
      { error: message("We could not save your sign-up. Please try again.", "We konden je aanmelding niet opslaan. Probeer het opnieuw.") },
      { status: 500 },
    );
  }

  const newsletter = await addNewsletterContact(email);
  if (newsletter.error) {
    console.error("[signup] Resend contact sync failed", {
      name: newsletter.error.name,
      message: newsletter.error.message,
    });
  }

  const submittedAt = new Intl.DateTimeFormat("nl-NL", {
    dateStyle: "full",
    timeStyle: "short",
    timeZone: "Europe/Amsterdam",
  }).format(new Date());

  const resend = new Resend(apiKey);
  const { error: emailError } = await resend.emails.send({
    from: `GetOut <notifications@${emailDomain}>`,
    to: [...notificationRecipients],
    subject: "Nieuwe GetOut-inschrijving",
    html: `
      <div style="font-family:Arial,sans-serif;color:#171613;line-height:1.6">
        <h1 style="font-size:24px;margin:0 0 16px">Nieuwe GetOut-inschrijving</h1>
        <p style="margin:0 0 8px"><strong>E-mailadres:</strong> ${escapeHtml(email)}</p>
        <p style="margin:0;color:#6f6a61"><strong>Tijdstip:</strong> ${escapeHtml(submittedAt)}</p>
      </div>
    `,
    text: `Nieuwe GetOut-inschrijving\n\nE-mailadres: ${email}\nTijdstip: ${submittedAt}`,
  });

  if (emailError) {
    console.error("[signup] Notification email failed", {
      name: emailError.name,
      message: emailError.message,
    });
    return Response.json(
      {
        error: message(
          "Your sign-up was saved, but the confirmation could not be sent yet.",
          "Je aanmelding is opgeslagen, maar de bevestiging kon nog niet worden verstuurd.",
        ),
      },
      { status: 502 },
    );
  }

  return Response.json({ ok: true });
}
