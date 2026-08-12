"use client";

import { FormEvent, useState } from "react";

const copy = {
  en: {
    genericError: "Something went wrong. Please try again.",
    success: "You are on the list.",
    welcome: "Welcome to GetOut.",
    email: "Email address",
    placeholder: "YOUR EMAIL ADDRESS",
    submitting: "JOINING…",
    submit: "JOIN THE LIST",
    consent: "I want to receive launch and product news from GetOut by email. I can unsubscribe at any time.",
  },
  nl: {
    genericError: "Er ging iets mis. Probeer het opnieuw.",
    success: "Je staat op de lijst.",
    welcome: "Welkom bij GetOut.",
    email: "E-mailadres",
    placeholder: "JOUW E-MAILADRES",
    submitting: "AANMELDEN…",
    submit: "MELD JE AAN",
    consent: "Ik wil lancerings- en productnieuws van GetOut per e-mail ontvangen. Afmelden kan op elk moment.",
  },
};

export function SignupForm({ locale }: { locale: "en" | "nl" }) {
  const text = copy[locale];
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
        headers: { "Content-Type": "application/json", "Accept-Language": locale },
        body: JSON.stringify({
          email,
          consent: formData.get("consent") === "yes",
          website: formData.get("website"),
          locale,
        }),
      });

      const result = (await response.json()) as { error?: string };

      if (!response.ok) {
        throw new Error(result.error ?? text.genericError);
      }

      setJoined(true);
    } catch (submitError) {
      setError(
        submitError instanceof Error
          ? submitError.message
          : text.genericError,
      );
    } finally {
      setSubmitting(false);
    }
  }

  if (joined) {
    return (
      <div className="signup-success" role="status">
        <span>✓</span>
        <div><strong>{text.success}</strong><small>{text.welcome}</small></div>
      </div>
    );
  }

  return (
    <form className="signup-form" onSubmit={submit} noValidate>
      <label className="sr-only" htmlFor="email">{text.email}</label>
      <input
        id="email"
        type="email"
        value={email}
        onChange={(event) => setEmail(event.target.value)}
        placeholder={text.placeholder}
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
        {submitting ? text.submitting : text.submit}{" "}
        <span aria-hidden="true">↗</span>
      </button>
      <label className="signup-consent">
        <input name="consent" type="checkbox" value="yes" disabled={submitting} required />
        <span>{text.consent}</span>
      </label>
      {error ? <p className="signup-error" id="signup-error" role="alert">{error}</p> : null}
    </form>
  );
}
