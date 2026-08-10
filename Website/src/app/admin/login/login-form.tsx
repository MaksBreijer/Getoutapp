"use client";

import { FormEvent, useState } from "react";
import { useRouter } from "next/navigation";

import styles from "../admin.module.css";

export function AdminLoginForm() {
  const router = useRouter();
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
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
          password,
          website: formData.get("website"),
        }),
      });
      const result = (await response.json()) as { error?: string };

      if (!response.ok) {
        throw new Error(result.error ?? "Inloggen is niet gelukt.");
      }

      router.replace("/admin");
      router.refresh();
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
      <label htmlFor="admin-password">Wachtwoord</label>
      <input
        id="admin-password"
        type="password"
        value={password}
        onChange={(event) => setPassword(event.target.value)}
        placeholder="Vul je wachtwoord in"
        autoComplete="current-password"
        minLength={8}
        maxLength={128}
        disabled={submitting}
        required
      />
      <label className={styles.honeypot} aria-hidden="true">
        Website
        <input name="website" type="text" tabIndex={-1} autoComplete="off" />
      </label>
      <button type="submit" disabled={submitting}>
        {submitting ? "INLOGGEN…" : "INLOGGEN"} <span>↗</span>
      </button>
      {error ? <p className={styles.formError} role="alert">{error}</p> : null}
    </form>
  );
}
