"use client";

import { FormEvent, useState } from "react";

import styles from "../admin.module.css";

export function AdminLoginForm() {
  const [email, setEmail] = useState("");
  const [sent, setSent] = useState(false);
  const [submitting, setSubmitting] = useState(false);
  const [error, setError] = useState("");

  async function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setSubmitting(true);
    setError("");

    const formData = new FormData(event.currentTarget);

    try {
      const response = await fetch("/api/admin/login", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          email,
          website: formData.get("website"),
        }),
      });
      const result = (await response.json()) as { error?: string };

      if (!response.ok) {
        throw new Error(result.error ?? "Inloggen is niet gelukt.");
      }

      setSent(true);
    } catch (submitError) {
      setError(
        submitError instanceof Error
          ? submitError.message
          : "Inloggen is niet gelukt.",
      );
    } finally {
      setSubmitting(false);
    }
  }

  if (sent) {
    return (
      <div className={styles.loginSuccess} role="status">
        <span>✓</span>
        <div>
          <strong>Controleer je inbox</strong>
          <p>Als dit adres beheerder is, ontvang je nu een veilige inloglink.</p>
        </div>
      </div>
    );
  }

  return (
    <form className={styles.loginForm} onSubmit={submit} noValidate>
      <label htmlFor="admin-email">E-mailadres</label>
      <input
        id="admin-email"
        type="email"
        value={email}
        onChange={(event) => setEmail(event.target.value)}
        placeholder="naam@gmail.com"
        autoComplete="email"
        maxLength={254}
        disabled={submitting}
        required
      />
      <label className={styles.honeypot} aria-hidden="true">
        Website
        <input name="website" type="text" tabIndex={-1} autoComplete="off" />
      </label>
      <button type="submit" disabled={submitting}>
        {submitting ? "LINK VERSTUREN…" : "STUUR INLOGLINK"} <span>↗</span>
      </button>
      {error ? <p className={styles.formError} role="alert">{error}</p> : null}
    </form>
  );
}
