import type { Metadata } from "next";
import Image from "next/image";
import Link from "next/link";

import { ContactForm } from "./contact-form";
import styles from "./contact.module.css";

export const metadata: Metadata = {
  title: "Contact",
  description: "Contact the GetOut team.",
};

export default function ContactPage() {
  return (
    <main className={styles.page}>
      <header className={styles.header}>
        <Link className={styles.brand} href="/">
          <Image src="/getout-logo.png" alt="GetOut" width={52} height={52} />
          <strong>GetOut</strong>
        </Link>
        <Link className={styles.back} href="/">BACK HOME <span>↗</span></Link>
      </header>

      <section className={styles.content}>
        <div className={styles.intro}>
          <p>CONTACT · GETOUT</p>
          <h1>Let’s get you<br /><em>out of bed.</em></h1>
          <span>Questions about the app, the tag, your founding-list signup, or something else? Send us a message.</span>
          <small>Replies go directly to the email address you enter.</small>
        </div>
        <div className={styles.formCard}>
          <p>YOUR MESSAGE</p>
          <ContactForm />
        </div>
      </section>
    </main>
  );
}
