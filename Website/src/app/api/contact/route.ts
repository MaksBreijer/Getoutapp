import { Resend } from "resend";

import { ADMIN_EMAILS } from "@/lib/admin-config";
import { createClient } from "@/lib/supabase/server";

export const runtime = "nodejs";

const emailPattern = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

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
  const localized = (english: string, dutch: string) => isDutch ? dutch : english;
  const contentLength = Number(request.headers.get("content-length") ?? 0);

  if (contentLength > 20_000) {
    return Response.json({ error: localized("The request is too large.", "De aanvraag is te groot.") }, { status: 413 });
  }

  let body: Record<string, unknown>;

  try {
    body = await request.json();
  } catch {
    return Response.json({ error: localized("Invalid request.", "Ongeldige aanvraag.") }, { status: 400 });
  }

  isDutch = body.locale === "nl";

  if (typeof body.website === "string" && body.website.length > 0) {
    return Response.json({ ok: true });
  }

  const name = typeof body.name === "string" ? body.name.trim() : "";
  const email = typeof body.email === "string" ? body.email.trim().toLowerCase() : "";
  const subject = typeof body.subject === "string" ? body.subject.trim() : "";
  const message = typeof body.message === "string" ? body.message.trim() : "";

  if (name.length < 2 || name.length > 100) {
    return Response.json({ error: localized("Enter your name.", "Vul je naam in.") }, { status: 400 });
  }

  if (email.length > 254 || !emailPattern.test(email)) {
    return Response.json({ error: localized("Enter a valid email address.", "Vul een geldig e-mailadres in.") }, { status: 400 });
  }

  if (subject.length < 2 || subject.length > 160) {
    return Response.json({ error: localized("Enter a subject.", "Vul een onderwerp in.") }, { status: 400 });
  }

  if (message.length < 10 || message.length > 5000) {
    return Response.json(
      { error: localized("Your message must be between 10 and 5,000 characters.", "Je bericht moet tussen de 10 en 5.000 tekens lang zijn.") },
      { status: 400 },
    );
  }

  const supabase = await createClient();
  const { error: databaseError } = await supabase.from("contact_messages").insert({
    name,
    email,
    subject,
    message,
    status: "new",
  });

  if (databaseError) {
    console.error("[contact] Database insert failed", { code: databaseError.code });
    return Response.json(
      { error: localized("We could not save your message. Please try again.", "We konden je bericht niet opslaan. Probeer het opnieuw.") },
      { status: 500 },
    );
  }

  const apiKey = process.env.RESEND_API_KEY;
  const emailDomain = process.env.RESEND_EMAIL_DOMAIN;

  if (apiKey && emailDomain && /^[a-z0-9.-]+$/i.test(emailDomain)) {
    const resend = new Resend(apiKey);
    const submittedAt = new Intl.DateTimeFormat("nl-NL", {
      dateStyle: "full",
      timeStyle: "short",
      timeZone: "Europe/Amsterdam",
    }).format(new Date());
    const safeMessage = escapeHtml(message).replace(/\n/g, "<br />");

    const results = await Promise.all(
      ADMIN_EMAILS.map((recipient) =>
        resend.emails.send({
          from: `GetOut <notifications@${emailDomain}>`,
          to: recipient,
          replyTo: email,
          subject: `GetOut contact: ${subject}`,
          html: `
            <div style="font-family:Arial,sans-serif;color:#171613;line-height:1.6">
              <h1 style="font-size:24px;margin:0 0 16px">Nieuw contactbericht</h1>
              <p style="margin:0 0 6px"><strong>Van:</strong> ${escapeHtml(name)} (${escapeHtml(email)})</p>
              <p style="margin:0 0 6px"><strong>Onderwerp:</strong> ${escapeHtml(subject)}</p>
              <p style="margin:0 0 18px;color:#6f6a61"><strong>Tijdstip:</strong> ${escapeHtml(submittedAt)}</p>
              <div style="padding:18px;background:#f4f0e6">${safeMessage}</div>
            </div>
          `,
          text: `Nieuw GetOut-contactbericht\n\nVan: ${name} (${email})\nOnderwerp: ${subject}\nTijdstip: ${submittedAt}\n\n${message}`,
        }),
      ),
    );

    const failed = results.filter((result) => result.error);
    if (failed.length > 0) {
      console.error("[contact] One or more notification emails failed", {
        failures: failed.length,
      });
    }
  }

  return Response.json({ ok: true });
}
