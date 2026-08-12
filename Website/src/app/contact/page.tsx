import type { Metadata } from "next";
import Image from "next/image";
import Link from "next/link";

import { SITE_NAME } from "@/lib/site";

import { ContactForm } from "./contact-form";
import styles from "./contact.module.css";

export const metadata: Metadata = {
  title: "Contact opnemen",
  description:
    "Neem contact op met GetOut voor vragen over de wekker-app, de GetOut-tag of je inschrijving voor de eerste oplage.",
  alternates: { canonical: "/contact" },
  openGraph: {
    title: "Contact opnemen | GetOut",
    description:
      "Stel je vraag over de GetOut-wekkerapp, de GetOut-tag of je inschrijving.",
    url: "/contact",
    siteName: SITE_NAME,
    locale: "nl_NL",
    type: "website",
    images: [
      {
        url: "/og-nl.png",
        width: 1200,
        height: 630,
        alt: "GetOut-wekker voor iPhone",
      },
    ],
  },
  twitter: {
    card: "summary_large_image",
    title: "Contact opnemen | GetOut",
    description:
      "Stel je vraag over de GetOut-wekkerapp, de GetOut-tag of je inschrijving.",
    images: ["/og-nl.png"],
  },
};

export default function ContactPage() {
  return (
    <main className={styles.page}>
      <header className={styles.header}>
        <Link className={styles.brand} href="/">
          <Image src="/getout-logo.png" alt="GetOut" width={52} height={52} />
          <strong>GetOut</strong>
        </Link>
        <Link className={styles.back} href="/">TERUG NAAR DE WEBSITE <span>↗</span></Link>
      </header>

      <section className={styles.content}>
        <div className={styles.intro}>
          <p>CONTACT · GETOUT</p>
          <h1>Wij helpen je<br /><em>uit bed.</em></h1>
          <span>Heb je een vraag over de wekker-app, de GetOut-tag, je inschrijving of iets anders? Stuur ons gerust een bericht.</span>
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
