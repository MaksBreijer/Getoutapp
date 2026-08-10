"use client";

import { FormEvent, useState } from "react";

export function SignupForm() {
  const [joined, setJoined] = useState(false);
  const [email, setEmail] = useState("");
  const [submitting, setSubmitting] = useState(false);
  const [error, setError] = useState("");

  async function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setSubmitting(true);
    setError("");

    const formData = new FormData(event.currentTarget);

    try {
      const response = await fetch("/api/signup", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          email,
          consent: formData.get("consent") === "yes",
          website: formData.get("website"),
        }),
      });

      const result = (await response.json()) as { error?: string };

      if (!response.ok) {
        throw new Error(result.error ?? "Er ging iets mis. Probeer het opnieuw.");
      }

      setJoined(true);
    } catch (submitError) {
      setError(
        submitError instanceof Error
          ? submitError.message
          : "Er ging iets mis. Probeer het opnieuw.",
      );
    } finally {
      setSubmitting(false);
    }
  }

  if (joined) {
    return (
      <div className="signup-success" role="status">
        <span>✓</span>
        <div><strong>Je staat op de lijst.</strong><small>Welkom bij de No Snooze Club.</small></div>
      </div>
    );
  }

  return (
    <form className="signup-form" onSubmit={submit} noValidate>
      <label className="sr-only" htmlFor="email">E-mailadres</label>
      <input
        id="email"
        type="email"
        value={email}
        onChange={(event) => setEmail(event.target.value)}
        placeholder="JOUW E-MAILADRES"
        autoComplete="email"
        inputMode="email"
        maxLength={254}
        aria-describedby={error ? "signup-error" : undefined}
        aria-invalid={Boolean(error)}
        disabled={submitting}
        required
      />
      <label className="signup-honeypot" aria-hidden="true">
        Website
        <input name="website" type="text" tabIndex={-1} autoComplete="off" />
      </label>
      <button type="submit" disabled={submitting}>
        {submitting ? "AANMELDEN…" : "MELD JE AAN"}{" "}
        <span aria-hidden="true">↗</span>
      </button>
      <label className="signup-consent">
        <input name="consent" type="checkbox" value="yes" disabled={submitting} required />
        <span>Ik wil lancerings- en productnieuws van GetOut per e-mail ontvangen. Afmelden kan op elk moment.</span>
      </label>
      {error ? <p className="signup-error" id="signup-error" role="alert">{error}</p> : null}
    </form>
  );
}
