import Image from "next/image";
import Link from "next/link";

import { ContactForm } from "./contact-form";
import styles from "./contact.module.css";

export function ContactPageContent({ locale }: { locale: "en" | "nl" }) {
  const isDutch = locale === "nl";
  return (
    <main className={styles.page} lang={isDutch ? "nl" : "en"}>
      <header className={styles.header}>
        <Link className={styles.brand} href={isDutch ? "/nl" : "/"}>
          <Image src="/getout-logo.png" alt="GetOut" width={52} height={52} />
          <strong>GetOut</strong>
        </Link>
        <div className={styles.actions}>
          <Link className={styles.language} href={isDutch ? "/contact" : "/nl/contact"} hrefLang={isDutch ? "en" : "nl"} lang={isDutch ? "en" : "nl"}>{isDutch ? "EN" : "NL"}</Link>
          <Link className={styles.back} href={isDutch ? "/nl" : "/"}>{isDutch ? "TERUG NAAR DE WEBSITE" : "BACK TO THE WEBSITE"} <span>↗</span></Link>
        </div>
      </header>

      <section className={styles.content}>
        <div className={styles.intro}>
          <p>CONTACT · GETOUT</p>
          <h1>{isDutch ? "Wij helpen je" : "We help you"}<br /><em>{isDutch ? "uit bed." : "get out."}</em></h1>
          <span>{isDutch ? "Heb je een vraag over de wekker-app, de GetOut-tag, je inschrijving of iets anders? Stuur ons gerust een bericht." : "Have a question about the alarm app, the GetOut tag, your sign-up or anything else? Send us a message."}</span>
          <small>{isDutch ? "Ons antwoord gaat rechtstreeks naar het e-mailadres dat je invult." : "Our reply goes directly to the email address you enter."}</small>
        </div>
        <div className={styles.formCard}>
          <p>{isDutch ? "JOUW BERICHT" : "YOUR MESSAGE"}</p>
          <ContactForm locale={locale} />
        </div>
      </section>
    </main>
  );
}
