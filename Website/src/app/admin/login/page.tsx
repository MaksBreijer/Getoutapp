import type { Metadata } from "next";
import Image from "next/image";
import Link from "next/link";

import styles from "../admin.module.css";
import { AdminLoginForm } from "./login-form";

export const metadata: Metadata = {
  title: "Beheerlogin",
  robots: { index: false, follow: false },
};

export default async function AdminLoginPage({
  searchParams,
}: {
  searchParams: Promise<{ error?: string }>;
}) {
  const params = await searchParams;

  return (
    <main className={styles.loginPage}>
      <section className={styles.loginCard}>
        <Link className={styles.loginBrand} href="/">
          <Image src="/getout-logo.png" alt="GetOut" width={58} height={58} />
          <span>GETOUT</span>
        </Link>
        <p className={styles.eyebrow}>BEVEILIGD BEHEER</p>
        <h1>Alles op één plek.</h1>
        <p className={styles.loginIntro}>
          Ontvang een eenmalige inloglink. Alleen goedgekeurde GetOut-adressen
          krijgen toegang.
        </p>
        {params.error ? (
          <p className={styles.loginNotice} role="alert">
            Deze link is verlopen of ongeldig. Vraag hieronder een nieuwe aan.
          </p>
        ) : null}
        <AdminLoginForm />
        <Link className={styles.backLink} href="/">← Terug naar de website</Link>
      </section>
    </main>
  );
}
