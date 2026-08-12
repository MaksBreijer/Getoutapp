"use client";

import { FormEvent, useState } from "react";

import styles from "./contact.module.css";

const copy = {
  en: { genericError: "Something went wrong. Please try again.", received: "Message received.", reply: "We will get back to you as soon as possible.", name: "Name", email: "Email", subject: "Subject", message: "Message", sending: "SENDING…", send: "SEND MESSAGE" },
  nl: { genericError: "Er ging iets mis. Probeer het opnieuw.", received: "Bericht ontvangen.", reply: "We nemen zo snel mogelijk contact met je op.", name: "Naam", email: "E-mail", subject: "Onderwerp", message: "Bericht", sending: "VERSTUREN…", send: "VERSTUUR BERICHT" },
};

export function ContactForm({ locale }: { locale: "en" | "nl" }) {
  const text = copy[locale];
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
        headers: { "Content-Type": "application/json", "Accept-Language": locale },
        body: JSON.stringify({ ...Object.fromEntries(formData), locale }),
      });
      const result = (await response.json()) as { error?: string };

      if (!response.ok) {
        throw new Error(result.error ?? text.genericError);
      }

      setSent(true);
      form.reset();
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

  if (sent) {
    return (
      <div className={styles.success} role="status">
        <span>✓</span>
        <div><strong>{text.received}</strong><p>{text.reply}</p></div>
      </div>
    );
  }

  return (
    <form className={styles.form} onSubmit={submit} noValidate>
      <div className={styles.formRow}>
        <label>{text.name}<input name="name" type="text" autoComplete="name" maxLength={100} required /></label>
        <label>{text.email}<input name="email" type="email" autoComplete="email" maxLength={254} required /></label>
      </div>
      <label>{text.subject}<input name="subject" type="text" maxLength={160} required /></label>
      <label>{text.message}<textarea name="message" rows={8} minLength={10} maxLength={5000} required /></label>
      <label className={styles.honeypot} aria-hidden="true">Website<input name="website" type="text" tabIndex={-1} autoComplete="off" /></label>
      <button type="submit" disabled={submitting}>{submitting ? text.sending : text.send}<span>↗</span></button>
      {error ? <p className={styles.error} role="alert">{error}</p> : null}
    </form>
  );
}
