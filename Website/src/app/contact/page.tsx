import type { Metadata } from "next";
import Image from "next/image";
import Link from "next/link";

import { ContactForm } from "./contact-form";
import styles from "./contact.module.css";

export const metadata: Metadata = {
  title: "Contact",
  description: "Neem contact op met het GetOut-team.",
};

export default function ContactPage() {
  return (
    <main className={styles.page}>
      <header className={styles.header}>
        <Link className={styles.brand} href="/">
          <Image src="/getout-logo.png" alt="GetOut" width={52} height={52} />
          <strong>GetOut</strong>
        </Link>
        <Link className={styles.back} href="/">TERUG NAAR HOME <span>↗</span></Link>
      </header>

      <section className={styles.content}>
        <div className={styles.intro}>
          <p>CONTACT · GETOUT</p>
          <h1>Wij helpen je<br /><em>uit bed.</em></h1>
          <span>Een vraag over de app, de tag, je inschrijving of iets anders? Stuur ons een bericht.</span>
          <small>Ons antwoord gaat rechtstreeks naar het e-mailadres dat je invult.</small>
        </div>
        <div className={styles.formCard}>
          <p>JOUW BERICHT</p>
          <ContactForm />
        </div>
      </section>
    </main>
  );
}
