import type { Metadata } from "next";
import Image from "next/image";

import {
  SITE_DESCRIPTION,
  SITE_NAME,
  SITE_TITLE,
  SITE_URL,
} from "@/lib/site";

import { AlarmDemo, SiteInteractions } from "./site-interactions";
import { SignupForm } from "./signup-form";

export const metadata: Metadata = {
  title: { absolute: SITE_TITLE },
  description: SITE_DESCRIPTION,
  alternates: { canonical: "/" },
};

const steps = [
  {
    number: "01",
    verb: "Instellen",
    title: "Stel je wekker in",
    copy: "Kies voor het slapengaan je tijd, geluid en schema in de GetOut-app.",
    glyph: "07:00",
  },
  {
    number: "02",
    verb: "Plaatsen",
    title: "Plaats de tag ergens anders",
    copy: "Bevestig de tag bij de badkamerspiegel, het koffiezetapparaat of op een andere plek waar jouw dag begint.",
    glyph: "24 STAPPEN",
  },
  {
    number: "03",
    verb: "Scannen",
    title: "Scan de NFC-tag",
    copy: "Loop naar de gekoppelde tag en scan hem met je iPhone. Als de wekker stopt, ben jij al uit bed.",
    glyph: "SCAN",
  },
];

const engineering = [
  {
    number: "01",
    title: "Ontworpen voor iPhone",
    copy: "Gebouwd rond de wekkerfuncties van Apple, zodat je alarm ook hoorbaar kan zijn wanneer Stille modus of Focus actief is.",
  },
  {
    number: "02",
    title: "Extra zekerheid",
    copy: "Druk je de melding weg, dan blijft je weksessie actief totdat je de gekoppelde tag scant.",
  },
  {
    number: "03",
    title: "Strikte modus",
    copy: "Voorkom dat je een ingestelde wekker half slapend aanpast, uitschakelt of verwijdert in de app.",
  },
  {
    number: "04",
    title: "Minder afleiding",
    copy: "Blokkeer desgewenst afleidende apps tijdens de eerste minuten van je ochtend.",
  },
];

const faqs = [
  {
    question: "Heb ik de officiële GetOut-tag nodig?",
    answer:
      "GetOut is ontworpen voor ondersteunde NFC-tags. De officiële GetOut-tag is getest, herkenbaar vormgegeven en direct klaar om te bevestigen.",
  },
  {
    question: "Waar kan ik de tag het beste plaatsen?",
    answer:
      "Kies een plek waar je ochtendroutine begint, bijvoorbeeld bij de badkamerspiegel, op de koelkast of naast het koffiezetapparaat. Het belangrijkste is dat de tag niet naast je bed hangt.",
  },
  {
    question: "Werkt GetOut ook op Android?",
    answer:
      "De eerste versie wordt ontwikkeld voor iPhone met iOS 26 of nieuwer. Android wordt op dit moment niet ondersteund.",
  },
  {
    question: "Is de wekker echt onmogelijk te stoppen?",
    answer:
      "Geen enkele externe iPhone-app kan voorkomen dat de eigenaar een app verwijdert, toestemmingen wijzigt of het apparaat uitschakelt. GetOut maakt het wel veel moeilijker om je wekker half slapend weg te drukken: de weksessie blijft actief totdat de gekoppelde tag is gecontroleerd.",
  },
  {
    question: "Welke gegevens bewaart de app van mijn tag?",
    answer:
      "GetOut bewaart een niet-omkeerbare digitale vingerafdruk van de tagcode. De oorspronkelijke tagcode en persoonlijke informatie worden hiervoor niet opgeslagen.",
  },
];

const structuredData = {
  "@context": "https://schema.org",
  "@graph": [
    {
      "@type": "Organization",
      "@id": `${SITE_URL}/#organization`,
      name: SITE_NAME,
      url: SITE_URL,
      logo: `${SITE_URL}/getout-logo.png`,
    },
    {
      "@type": "WebSite",
      "@id": `${SITE_URL}/#website`,
      url: SITE_URL,
      name: SITE_NAME,
      description: SITE_DESCRIPTION,
      inLanguage: "nl-NL",
      publisher: { "@id": `${SITE_URL}/#organization` },
    },
    {
      "@type": "FAQPage",
      "@id": `${SITE_URL}/#veelgestelde-vragen`,
      inLanguage: "nl-NL",
      mainEntity: faqs.map((faq) => ({
        "@type": "Question",
        name: faq.question,
        acceptedAnswer: {
          "@type": "Answer",
          text: faq.answer,
        },
      })),
    },
  ],
};

export default function Home() {
  return (
    <main id="top">
      <SiteInteractions />
      <script
        type="application/ld+json"
        dangerouslySetInnerHTML={{
          __html: JSON.stringify(structuredData).replace(/</g, "\\u003c"),
        }}
      />
      <div className="announcement">
        <span>DE EERSTE OPLAGE KOMT ERAAN</span>
        <i />
        <span>GEMAAKT VOOR IPHONE</span>
        <i />
        <span>GEEN ABONNEMENT GEPLAND</span>
      </div>

      <header className="header-wrap">
        <nav className="pill-nav shell" aria-label="Hoofdnavigatie">
          <a className="brand" href="#top" aria-label="GetOut homepagina">
            <span className="brand-mark" aria-hidden="true">
              <Image
                src="/getout-logo.png"
                alt=""
                width={415}
                height={415}
                sizes="45px"
                priority
              />
            </span>
            <strong>GetOut</strong>
          </a>

          <div className="nav-links">
            <a href="#how">Hoe het werkt</a>
            <a href="#product">GetOut-tag</a>
            <a href="#different">Waarom GetOut</a>
            <a href="#faq">FAQ</a>
          </div>

          <a className="nav-cta" href="#drop">Meld je aan <span>↗</span></a>
        </nav>
      </header>

      <section className="hero shell" aria-labelledby="hero-title">
        <div className="hero-copy" data-reveal>
          <p className="kicker"><span /> DE WEKKER DIE JE UIT BED LAAT KOMEN</p>
          <h1 id="hero-title">De <em>uitknop</em> van je wekker hangt ergens anders.</h1>
          <p className="hero-lede">
            GetOut is een wekker-app voor iPhone. De wekker stopt pas als je uit bed bent, naar de gekoppelde NFC-tag bent gelopen en die scant. Geen puzzels. Geen discussie. Gewoon: voeten op de vloer.
          </p>
          <div className="hero-actions">
            <a className="button primary-button" href="#drop">Meld je aan voor de eerste oplage <span>↗</span></a>
            <a className="watch-link" href="#how"><span aria-hidden="true">▶</span> Bekijk hoe het werkt</a>
          </div>
          <div className="hero-trust">
            <div><strong>iOS 26+</strong><small>WEKKER-APP VOOR IPHONE</small></div>
            <div><strong>NFC</strong><small>TAG ZONDER BATTERIJ</small></div>
            <div><strong>1×</strong><small>GEEN MAANDELIJKSE KOSTEN</small></div>
          </div>
        </div>

        <div className="hero-media" data-reveal>
          <Image
            src="/getout-hero-mockup-v2.png"
            alt="Een iPhone scant een oranje GetOut-tag naast een wastafel"
            fill
            priority
            sizes="(max-width: 1060px) 100vw, 57vw"
          />
          <div className="media-badge badge-top"><span>01</span> PLAATS HEM VER VAN JE BED</div>
          <div className="media-badge badge-bottom"><span>02</span> SCAN OM TE STOPPEN</div>
          <div className="hero-corner-mark" aria-hidden="true">GA</div>
        </div>
      </section>

      <section className="benefit-ribbon" aria-label="Voordelen van GetOut">
        <div>
          <span>INSTELLEN</span><b>✦</b><span>PLAATSEN</span><b>✦</b><span>SCANNEN</span><b>✦</b><span>JE BENT OP</span><b>✦</b>
          <span>INSTELLEN</span><b>✦</b><span>PLAATSEN</span><b>✦</b><span>SCANNEN</span><b>✦</b><span>JE BENT OP</span><b>✦</b>
        </div>
      </section>

      <section className="manifesto shell section" aria-labelledby="manifesto-title">
        <p className="section-index"><span>01</span> HET PROBLEEM</p>
        <div className="manifesto-grid" data-reveal>
          <h2 id="manifesto-title">Wilskracht is geen betrouwbare <em>wekkerfunctie.</em></h2>
          <div className="manifesto-copy">
            <p>Je avondzelf wil echt opstaan. Je ochtendzelf is half in slaap, heeft de uitknop in de hand en is verrassend goed in smoesjes bedenken.</p>
            <p>GetOut haalt die beslissing weg bij je bed. De NFC-tag wordt het eindpunt van je wekker en het begin van je ochtend.</p>
          </div>
        </div>

        <div className="choice-grid">
          <article className="choice-card muted-choice" data-reveal>
            <div className="choice-head"><span>GEWONE WEKKER</span><b>TE MAKKELIJK</b></div>
            <strong className="choice-time">07:00</strong>
            <div className="ordinary-stop"><span>STOP</span><small>ÉÉN TIK VANUIT BED</small></div>
            <p>Beslissing genomen terwijl je half slaapt.<br />Je ochtend opnieuw uitgesteld.</p>
          </article>
          <article className="choice-card getout-choice" data-reveal>
            <div className="choice-head"><span>GETOUT</span><b>FYSIEK AFRONDEN</b></div>
            <strong className="choice-time">07:00</strong>
            <div className="distance-line"><i /><span>BED</span><em>24 STAPPEN</em><span>TAG</span><i /></div>
            <div className="getout-stop"><span>SCAN DE TAG</span><small>IN DE BADKAMER</small></div>
            <p>Beslissing de avond ervoor genomen.<br />Je ochtend is al in beweging.</p>
          </article>
        </div>
      </section>

      <section className="how section" id="how" aria-labelledby="how-title">
        <div className="shell">
          <p className="section-index dark-index"><span>02</span> HOE HET WERKT</p>
          <div className="how-heading" data-reveal>
            <h2 id="how-title">Drie stappen.<br /><em>Geen discussie.</em></h2>
            <p>Stel GetOut één keer in. Zodra de wekker gaat, ligt je route uit bed al vast.</p>
          </div>

          <AlarmDemo />

          <div className="steps">
            {steps.map((step) => (
              <article className="step-card" key={step.number} data-reveal>
                <div className="step-meta"><span>{step.number}</span><b>{step.verb}</b></div>
                <div className={`step-art step-art-${step.number}`} aria-hidden="true">
                  <div className="step-rings"><i /><i /><i /></div>
                  <strong>{step.glyph}</strong>
                </div>
                <h3>{step.title}</h3>
                <p>{step.copy}</p>
              </article>
            ))}
          </div>
        </div>
      </section>

      <section className="product shell section" id="product" aria-labelledby="product-title">
        <p className="section-index"><span>03</span> DE GETOUT-TAG</p>
        <div className="product-grid">
          <div className="product-image-wrap" data-reveal>
            <Image
              src="/getout-tag-mockup-v2.png"
              alt="Productconcept van de oranje GetOut NFC-tag, bevestigingsstrip en crèmekleurige verpakking"
              fill
              sizes="(max-width: 760px) 100vw, 53vw"
            />
            <div className="product-note note-material"><span>01</span> MAT, ZACHT AANVOELEND CONCEPT</div>
            <div className="product-note note-mount"><span>02</span> VERWIJDERBARE BEVESTIGING</div>
          </div>

          <div className="product-panel" data-reveal>
            <p className="kicker"><span /> EEN KLEINE TAG MET ÉÉN DUIDELIJKE TAAK</p>
            <h2 id="product-title">Plaats de uitknop <em>waar jij wakker wilt worden.</em></h2>
            <p className="product-lede">Koppel de NFC-tag eenmalig, geef hem een vaste plek en laat afstand doen wat motivatie niet voor elkaar krijgt.</p>

            <div className="included-list">
              <div><span>✓</span><p><strong>Officiële GetOut-tag</strong><small>Concept: 40 mm, NFC zonder batterij</small></p></div>
              <div><span>✓</span><p><strong>Verwijderbare bevestiging</strong><small>Voor de badkamer, keuken of hal</small></p></div>
              <div><span>✓</span><p><strong>Toegang tot de GetOut-app</strong><small>Bedoeld als eenmalige aankoop</small></p></div>
            </div>

            <div className="offer-card">
              <div><small>EERSTE OPLAGE · CONCEPTPRIJS</small><strong>€29</strong></div>
              <a className="button dark-button" href="#drop">Meld je aan <span>↗</span></a>
            </div>
            <p className="concept-note">Productmaterialen, definitieve prijs en verpakking zijn nog in ontwikkeling.</p>
          </div>
        </div>
      </section>

      <section className="different section" id="different" aria-labelledby="different-title">
        <div className="shell">
          <p className="section-index dark-index"><span>04</span> WAAROM GETOUT</p>
          <div className="different-heading" data-reveal>
            <div>
              <p className="kicker orange-kicker"><span /> MEER DAN ALLEEN EEN NFC-TAG</p>
              <h2 id="different-title">Gemaakt voor het moment waarop je motivatie <em>nog slaapt.</em></h2>
            </div>
            <div className="engine-phone" aria-label="Conceptscherm van een actieve GetOut-wekker">
              <div className="engine-top"><span>GETOUT</span><span>•••</span></div>
              <div className="engine-time"><small>GOEDEMORGEN</small><strong>07:00</strong><span>Weksessie actief</span></div>
              <div className="engine-pulse"><i /><i /><i /><i /><i /><i /><i /></div>
              <div className="engine-action">SCAN DE TAG OM TE STOPPEN <span>⌁</span></div>
            </div>
          </div>

          <div className="engineering-grid">
            {engineering.map((feature) => (
              <article key={feature.number} data-reveal>
                <span>{feature.number}</span>
                <h3>{feature.title}</h3>
                <p>{feature.copy}</p>
              </article>
            ))}
          </div>

          <p className="honesty-line">Ontworpen om half slapend uitschakelen tegen te gaan, zonder onmogelijke beloftes over wat een externe app op iPhone kan blokkeren.</p>
        </div>
      </section>

      <section className="promise shell section" aria-labelledby="promise-title">
        <p className="section-index"><span>05</span> DE GETOUT-BELOFTE</p>
        <div className="promise-inner" data-reveal>
          <span className="promise-sun" aria-hidden="true">◒</span>
          <h2 id="promise-title">Je hebt niet meer motivatie nodig.<br /><em>Je hebt minder discussie nodig.</em></h2>
          <p>Voor mensen die hun wekker met goede bedoelingen zetten en zichzelf om 07:00 uur nét iets te goed kennen.</p>
          <small>GETOUT · OCHTENDREGEL № 01</small>
        </div>
      </section>

      <section className="faq shell section" id="faq" aria-labelledby="faq-title">
        <p className="section-index"><span>06</span> VEELGESTELDE VRAGEN</p>
        <div className="faq-grid" data-reveal>
          <div>
            <h2 id="faq-title">Voordat je<br /><em>de wekker zet.</em></h2>
            <p>Eerlijke antwoorden over ondersteuning, plaatsing en hoe GetOut werkt.</p>
          </div>
          <div className="faq-list">
            {faqs.map((faq) => (
              <details key={faq.question}>
                <summary>{faq.question}<span>+</span></summary>
                <p>{faq.answer}</p>
              </details>
            ))}
          </div>
        </div>
      </section>

      <section className="drop" id="drop" aria-labelledby="drop-title">
        <div className="drop-sun" aria-hidden="true" />
        <div className="shell drop-inner" data-reveal>
          <p className="kicker"><span /> DE EERSTE OPLAGE</p>
          <h2 id="drop-title">Morgenochtend<br />begint <em>vanavond.</em></h2>
          <p>Meld je aan voor nieuws over de lancering, toegang tot de app en de eerste oplage van de officiële GetOut-tag.</p>
          <SignupForm />
          <small>GEEN NEPPE AFTELKLOK. GEEN SPAM. ALLEEN GETOUT-NIEUWS.</small>
        </div>
      </section>

      <footer>
        <div className="shell footer-main">
          <div className="footer-brand">
            <Image
              className="footer-logo"
              src="/getout-logo.png"
              alt="GetOut"
              width={415}
              height={415}
              sizes="90px"
            />
            <p>De NFC-wekker voor iPhone<br />die je aan de andere kant van de kamer stopt.</p>
          </div>
          <div className="footer-links">
            <div><strong>PRODUCT</strong><a href="#how">Hoe het werkt</a><a href="#product">GetOut-tag</a><a href="#different">Waarom GetOut</a></div>
            <div><strong>HELP</strong><a href="#faq">FAQ</a><a href="#drop">Eerste oplage</a><a href="/admin">Dashboard</a><a href="#top">Terug naar boven</a></div>
            <div><strong>CONTACT</strong><a href="/contact">Neem contact op</a><a href="#faq">Veelgestelde vragen</a></div>
          </div>
        </div>
        <div className="shell footer-bottom">
          <span>© 2026 GETOUT</span><span>TAPTOWAKE.COM</span><span>AMSTERDAM, NL</span>
        </div>
      </footer>
    </main>
  );
}
