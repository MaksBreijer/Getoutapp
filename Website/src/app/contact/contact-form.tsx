"use client";

import { FormEvent, useState } from "react";

import styles from "./contact.module.css";

export function ContactForm() {
  const [sent, setSent] = useState(false);
  const [submitting, setSubmitting] = useState(false);
  const [error, setError] = useState("");

  async function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setSubmitting(true);
    setError("");
    const form = event.currentTarget;
    const formData = new FormData(form);

    try {
      const response = await fetch("/api/contact", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify(Object.fromEntries(formData)),
      });
      const result = (await response.json()) as { error?: string };

      if (!response.ok) {
        throw new Error(result.error ?? "Er ging iets mis. Probeer het opnieuw.");
      }

      setSent(true);
      form.reset();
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

  if (sent) {
    return (
      <div className={styles.success} role="status">
        <span>✓</span>
        <div><strong>Bericht ontvangen.</strong><p>We nemen zo snel mogelijk contact met je op.</p></div>
      </div>
    );
  }

  return (
    <form className={styles.form} onSubmit={submit} noValidate>
      <div className={styles.formRow}>
        <label>Naam<input name="name" type="text" autoComplete="name" maxLength={100} required /></label>
        <label>E-mail<input name="email" type="email" autoComplete="email" maxLength={254} required /></label>
      </div>
      <label>Onderwerp<input name="subject" type="text" maxLength={160} required /></label>
      <label>Bericht<textarea name="message" rows={8} minLength={10} maxLength={5000} required /></label>
      <label className={styles.honeypot} aria-hidden="true">Website<input name="website" type="text" tabIndex={-1} autoComplete="off" /></label>
      <button type="submit" disabled={submitting}>{submitting ? "VERSTUREN…" : "VERSTUUR BERICHT"}<span>↗</span></button>
      {error ? <p className={styles.error} role="alert">{error}</p> : null}
    </form>
  );
}
