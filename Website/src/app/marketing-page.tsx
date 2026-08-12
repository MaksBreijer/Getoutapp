import Image from "next/image";

import {
  SITE_DESCRIPTION,
  SITE_DESCRIPTION_NL,
  SITE_NAME,
  SITE_URL,
} from "@/lib/site";

import { AppPreview } from "./app-preview";
import { AlarmDemo, SiteInteractions } from "./site-interactions";
import { SignupForm } from "./signup-form";

const stepsByLocale = {
  en: [
    { number: "01", verb: "Set", title: "Set your alarm", copy: "Choose your time, sound and schedule in the GetOut app before you go to sleep.", glyph: "07:00" },
    { number: "02", verb: "Place", title: "Put the tag somewhere else", copy: "Attach the tag by the bathroom mirror, coffee machine or wherever your day begins.", glyph: "24 STEPS" },
    { number: "03", verb: "Scan", title: "Scan the GetOut tag", copy: "Walk to the paired tag and scan it with your iPhone. By the time the alarm stops, you are already out of bed.", glyph: "SCAN" },
  ],
  nl: [
    { number: "01", verb: "Instellen", title: "Stel je wekker in", copy: "Kies voor het slapengaan je tijd, geluid en schema in de GetOut-app.", glyph: "07:00" },
    { number: "02", verb: "Plaatsen", title: "Plaats de tag ergens anders", copy: "Bevestig de tag bij de badkamerspiegel, het koffiezetapparaat of op een andere plek waar jouw dag begint.", glyph: "24 STAPPEN" },
    { number: "03", verb: "Scannen", title: "Scan de GetOut-tag", copy: "Loop naar de gekoppelde tag en scan hem met je iPhone. Als de wekker stopt, ben jij al uit bed.", glyph: "SCAN" },
  ],
};

const engineeringByLocale = {
  en: [
    { number: "01", title: "Designed for iPhone", copy: "Built around Apple’s alarm features, so your alarm can still be heard when Silent Mode or Focus is active." },
    { number: "02", title: "Extra certainty", copy: "Dismiss the notification and your wake-up session still stays active until you scan the paired tag." },
    { number: "03", title: "Strict mode", copy: "Prevent yourself from changing, disabling or deleting a set alarm in the app while half asleep." },
    { number: "04", title: "Fewer distractions", copy: "Optionally block distracting apps during the first few minutes of your morning." },
  ],
  nl: [
    { number: "01", title: "Ontworpen voor iPhone", copy: "Gebouwd rond de wekkerfuncties van Apple, zodat je alarm ook hoorbaar kan zijn wanneer Stille modus of Focus actief is." },
    { number: "02", title: "Extra zekerheid", copy: "Druk je de melding weg, dan blijft je weksessie actief totdat je de gekoppelde tag scant." },
    { number: "03", title: "Strikte modus", copy: "Voorkom dat je een ingestelde wekker half slapend aanpast, uitschakelt of verwijdert in de app." },
    { number: "04", title: "Minder afleiding", copy: "Blokkeer desgewenst afleidende apps tijdens de eerste minuten van je ochtend." },
  ],
};

const faqsByLocale = {
  en: [
    { question: "Do I need the official GetOut tag?", answer: "The official GetOut tag is tested, easy to recognise and ready to attach and pair straight away." },
    { question: "Where should I put the tag?", answer: "Choose a place where your morning routine begins, such as the bathroom mirror, fridge or coffee machine. The most important thing is that the tag is not next to your bed." },
    { question: "Does GetOut work on Android?", answer: "The first version is being developed for iPhone with iOS 26 or later. Android is not currently supported." },
    { question: "Is the alarm really impossible to stop?", answer: "No third-party iPhone app can prevent its owner from deleting an app, changing permissions or switching off the device. GetOut does make it much harder to dismiss your alarm while half asleep: the wake-up session remains active until the paired tag has been checked." },
    { question: "What data does the app store from my tag?", answer: "GetOut stores a one-way digital fingerprint of the tag code. The original tag code and personal information are not stored for this purpose." },
  ],
  nl: [
    { question: "Heb ik de officiële GetOut-tag nodig?", answer: "De officiële GetOut-tag is getest, herkenbaar vormgegeven en direct klaar om te bevestigen en te koppelen." },
    { question: "Waar kan ik de tag het beste plaatsen?", answer: "Kies een plek waar je ochtendroutine begint, bijvoorbeeld bij de badkamerspiegel, op de koelkast of naast het koffiezetapparaat. Het belangrijkste is dat de tag niet naast je bed hangt." },
    { question: "Werkt GetOut ook op Android?", answer: "De eerste versie wordt ontwikkeld voor iPhone met iOS 26 of nieuwer. Android wordt op dit moment niet ondersteund." },
    { question: "Is de wekker echt onmogelijk te stoppen?", answer: "Geen enkele externe iPhone-app kan voorkomen dat de eigenaar een app verwijdert, toestemmingen wijzigt of het apparaat uitschakelt. GetOut maakt het wel veel moeilijker om je wekker half slapend weg te drukken: de weksessie blijft actief totdat de gekoppelde tag is gecontroleerd." },
    { question: "Welke gegevens bewaart de app van mijn tag?", answer: "GetOut bewaart een niet-omkeerbare digitale vingerafdruk van de tagcode. De oorspronkelijke tagcode en persoonlijke informatie worden hiervoor niet opgeslagen." },
  ],
};

export function MarketingPage({ locale }: { locale: "en" | "nl" }) {
  const isDutch = locale === "nl";
  const steps = stepsByLocale[locale];
  const engineering = engineeringByLocale[locale];
  const faqs = faqsByLocale[locale];
  const t = (english: string, dutch: string) => isDutch ? dutch : english;
  const structuredData = {
    "@context": "https://schema.org",
    "@graph": [
      { "@type": "Organization", "@id": `${SITE_URL}/#organization`, name: SITE_NAME, url: SITE_URL, logo: `${SITE_URL}/getout-logo.png` },
      { "@type": "WebSite", "@id": `${SITE_URL}/#website`, url: isDutch ? `${SITE_URL}/nl` : SITE_URL, name: SITE_NAME, description: isDutch ? SITE_DESCRIPTION_NL : SITE_DESCRIPTION, inLanguage: isDutch ? "nl-NL" : "en", publisher: { "@id": `${SITE_URL}/#organization` } },
      { "@type": "FAQPage", "@id": `${SITE_URL}/${isDutch ? "nl#veelgestelde-vragen" : "#frequently-asked-questions"}`, inLanguage: isDutch ? "nl-NL" : "en", mainEntity: faqs.map((faq) => ({ "@type": "Question", name: faq.question, acceptedAnswer: { "@type": "Answer", text: faq.answer } })) },
    ],
  };
  return (
    <main id="top" lang={isDutch ? "nl" : "en"}>
      <SiteInteractions />
      <script
        type="application/ld+json"
        dangerouslySetInnerHTML={{
          __html: JSON.stringify(structuredData).replace(/</g, "\\u003c"),
        }}
      />
      <div className="announcement">
        <span>{t("THE FIRST DROP IS COMING", "DE EERSTE OPLAGE KOMT ERAAN")}</span>
        <i />
        <span>{t("MADE FOR IPHONE", "GEMAAKT VOOR IPHONE")}</span>
        <i />
        <span>{t("NO SUBSCRIPTION PLANNED", "GEEN ABONNEMENT GEPLAND")}</span>
      </div>

      <header className="header-wrap">
        <nav className="pill-nav shell" aria-label={t("Main navigation", "Hoofdnavigatie")}>
          <a className="brand" href="#top" aria-label={t("GetOut homepage", "GetOut homepagina")}>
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
            <a href="#how">{t("How it works", "Hoe het werkt")}</a>
            <a href="#app">{t("The app", "De app")}</a>
            <a href="#product">{t("GetOut tag", "GetOut-tag")}</a>
            <a href="#different">{t("Why GetOut", "Waarom GetOut")}</a>
            <a href="#faq">FAQ</a>
          </div>

          <div className="nav-actions">
            <a
              className="language-switch"
              href={isDutch ? "/" : "/nl"}
              hrefLang={isDutch ? "en" : "nl"}
              lang={isDutch ? "en" : "nl"}
              aria-label={t("Bekijk de website in het Nederlands", "View the website in English")}
            >
              {isDutch ? "EN" : "NL"}
            </a>
            <a className="nav-cta" href="#drop">{t("Join the list", "Meld je aan")} <span>↗</span></a>
          </div>
        </nav>
      </header>

      <section className="hero shell" aria-labelledby="hero-title">
        <div className="hero-copy" data-reveal>
          <p className="kicker"><span /> {t("THE ALARM THAT GETS YOU OUT OF BED", "DE WEKKER DIE JE UIT BED LAAT KOMEN")}</p>
          <h1 id="hero-title">
            {isDutch ? <>De <em>uitknop</em> van je wekker hangt ergens anders.</> : <>Your alarm&apos;s <em>off switch</em> lives somewhere else.</>}
          </h1>
          <p className="hero-lede">
            {t(
              "GetOut is an alarm app for iPhone. The alarm only stops after you get out of bed, walk to your paired GetOut tag and scan it. No puzzles. No debate. Just feet on the floor.",
              "GetOut is een wekker-app voor iPhone. De wekker stopt pas als je uit bed bent, naar de gekoppelde GetOut-tag bent gelopen en die scant. Geen puzzels. Geen discussie. Gewoon: voeten op de vloer.",
            )}
          </p>
          <div className="hero-actions">
            <a className="button primary-button" href="#drop">{t("Join the first drop", "Meld je aan voor de eerste oplage")} <span>↗</span></a>
            <a className="watch-link" href="#how"><span aria-hidden="true">▶</span> {t("See how it works", "Bekijk hoe het werkt")}</a>
          </div>
          <div className="hero-trust">
            <div><strong>iOS 26+</strong><small>{t("ALARM APP FOR IPHONE", "WEKKER-APP VOOR IPHONE")}</small></div>
            <div><strong>0×</strong><small>{t("CHARGE THE TAG", "DE TAG OPLADEN")}</small></div>
            <div><strong>1×</strong><small>{t("NO MONTHLY FEES", "GEEN MAANDELIJKSE KOSTEN")}</small></div>
          </div>
        </div>

        <div className="hero-media" data-reveal>
          <Image
            src="/getout-hero-mockup-v2.png"
            alt={t("An iPhone scans an orange GetOut tag beside a sink", "Een iPhone scant een oranje GetOut-tag naast een wastafel")}
            fill
            priority
            sizes="(max-width: 1060px) 100vw, 57vw"
          />
          <div className="media-badge badge-top"><span>01</span> {t("PLACE IT AWAY FROM YOUR BED", "PLAATS HEM VER VAN JE BED")}</div>
          <div className="media-badge badge-bottom"><span>02</span> {t("SCAN TO STOP", "SCAN OM TE STOPPEN")}</div>
          <div className="hero-corner-mark" aria-hidden="true">{t("GO", "GA")}</div>
        </div>
      </section>

      <section className="benefit-ribbon" aria-label={t("Benefits of GetOut", "Voordelen van GetOut")}>
        <div>
          <span>{t("SET", "INSTELLEN")}</span><b>✦</b><span>{t("PLACE", "PLAATSEN")}</span><b>✦</b><span>{t("SCAN", "SCANNEN")}</span><b>✦</b><span>{t("YOU ARE UP", "JE BENT OP")}</span><b>✦</b>
          <span>{t("SET", "INSTELLEN")}</span><b>✦</b><span>{t("PLACE", "PLAATSEN")}</span><b>✦</b><span>{t("SCAN", "SCANNEN")}</span><b>✦</b><span>{t("YOU ARE UP", "JE BENT OP")}</span><b>✦</b>
        </div>
      </section>

      <section className="manifesto shell section" aria-labelledby="manifesto-title">
        <p className="section-index"><span>01</span> {t("THE PROBLEM", "HET PROBLEEM")}</p>
        <div className="manifesto-grid" data-reveal>
          <h2 id="manifesto-title">
            {isDutch ? <>Wilskracht is geen betrouwbare <em>wekkerfunctie.</em></> : <>Willpower is not a reliable <em>alarm feature.</em></>}
          </h2>
          <div className="manifesto-copy">
            <p>{t("Your evening self genuinely wants to get up. Your morning self is half asleep, has the off switch within reach and is surprisingly good at making excuses.", "Je avondzelf wil echt opstaan. Je ochtendzelf is half in slaap, heeft de uitknop in de hand en is verrassend goed in smoesjes bedenken.")}</p>
            <p>{t("GetOut takes that decision away from your bed. The GetOut tag becomes the end of your alarm and the beginning of your morning.", "GetOut haalt die beslissing weg bij je bed. De GetOut-tag wordt het eindpunt van je wekker en het begin van je ochtend.")}</p>
          </div>
        </div>

        <div className="choice-grid">
          <article className="choice-card muted-choice" data-reveal>
            <div className="choice-head"><span>{t("REGULAR ALARM", "GEWONE WEKKER")}</span><b>{t("TOO EASY", "TE MAKKELIJK")}</b></div>
            <strong className="choice-time">07:00</strong>
            <div className="ordinary-stop"><span>STOP</span><small>{t("ONE TAP FROM BED", "ÉÉN TIK VANUIT BED")}</small></div>
            <p>{t("Decision made while half asleep.", "Beslissing genomen terwijl je half slaapt.")}<br />{t("Your morning postponed again.", "Je ochtend opnieuw uitgesteld.")}</p>
          </article>
          <article className="choice-card getout-choice" data-reveal>
            <div className="choice-head"><span>GETOUT</span><b>{t("PHYSICAL FINISH", "FYSIEK AFRONDEN")}</b></div>
            <strong className="choice-time">07:00</strong>
            <div className="distance-line"><i /><span>BED</span><em>{t("24 STEPS", "24 STAPPEN")}</em><span>TAG</span><i /></div>
            <div className="getout-stop"><span>{t("SCAN THE TAG", "SCAN DE TAG")}</span><small>{t("IN THE BATHROOM", "IN DE BADKAMER")}</small></div>
            <p>{t("Decision made the night before.", "Beslissing de avond ervoor genomen.")}<br />{t("Your morning is already moving.", "Je ochtend is al in beweging.")}</p>
          </article>
        </div>
      </section>

      <section className="how section" id="how" aria-labelledby="how-title">
        <div className="shell">
          <p className="section-index dark-index"><span>02</span> {t("HOW IT WORKS", "HOE HET WERKT")}</p>
          <div className="how-heading" data-reveal>
            <h2 id="how-title">{t("Three steps.", "Drie stappen.")}<br /><em>{t("No debate.", "Geen discussie.")}</em></h2>
            <p>{t("Set up GetOut once. When the alarm sounds, your route out of bed is already decided.", "Stel GetOut één keer in. Zodra de wekker gaat, ligt je route uit bed al vast.")}</p>
          </div>

          <AlarmDemo locale={locale} />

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

      <section className="app-showcase shell section" id="app" aria-labelledby="app-title">
        <p className="section-index"><span>03</span> {t("INSIDE THE APP", "IN DE APP")}</p>
        <div className="app-showcase-heading" data-reveal>
          <h2 id="app-title">
            {isDutch ? <>Zo ziet <em>opstaan</em> eruit.</> : <>This is what <em>getting up</em> looks like.</>}
          </h2>
          <p>{t("Explore real screens from the current GetOut build—from reclaiming lost mornings to setting your first alarm.", "Bekijk echte schermen uit de huidige GetOut-versie: van verloren ochtenden terugwinnen tot je eerste wekker instellen.")}</p>
        </div>
        <AppPreview locale={locale} />
      </section>

      <section className="product shell section" id="product" aria-labelledby="product-title">
        <p className="section-index"><span>04</span> {t("THE GETOUT TAG", "DE GETOUT-TAG")}</p>
        <div className="product-grid">
          <div className="product-image-wrap" data-reveal>
            <Image
              src="/getout-tag-mockup-v2.png"
              alt={t("Product concept of the orange GetOut tag, mounting strip and cream packaging", "Productconcept van de oranje GetOut-tag, bevestigingsstrip en crèmekleurige verpakking")}
              fill
              sizes="(max-width: 760px) 100vw, 53vw"
            />
            <div className="product-note note-material"><span>01</span> {t("MATTE, SOFT-TOUCH CONCEPT", "MAT, ZACHT AANVOELEND CONCEPT")}</div>
            <div className="product-note note-mount"><span>02</span> {t("REMOVABLE MOUNT", "VERWIJDERBARE BEVESTIGING")}</div>
          </div>

          <div className="product-panel" data-reveal>
            <p className="kicker"><span /> {t("A SMALL TAG WITH ONE CLEAR JOB", "EEN KLEINE TAG MET ÉÉN DUIDELIJKE TAAK")}</p>
            <h2 id="product-title">
              {isDutch ? <>Plaats de uitknop <em>waar jij wakker wilt worden.</em></> : <>Put the off switch <em>where you want to wake up.</em></>}
            </h2>
            <p className="product-lede">{t("Pair the GetOut tag once, give it a permanent place and let distance do what motivation cannot.", "Koppel de GetOut-tag eenmalig, geef hem een vaste plek en laat afstand doen wat motivatie niet voor elkaar krijgt.")}</p>

            <div className="included-list">
              <div><span>✓</span><p><strong>{t("Official GetOut tag", "Officiële GetOut-tag")}</strong><small>{t("Concept: 40 mm, no battery required", "Concept: 40 mm, zonder batterij")}</small></p></div>
              <div><span>✓</span><p><strong>{t("Removable mount", "Verwijderbare bevestiging")}</strong><small>{t("For the bathroom, kitchen or hallway", "Voor de badkamer, keuken of hal")}</small></p></div>
              <div><span>✓</span><p><strong>{t("Access to the GetOut app", "Toegang tot de GetOut-app")}</strong><small>{t("Intended as a one-time purchase", "Bedoeld als eenmalige aankoop")}</small></p></div>
            </div>

            <div className="offer-card">
              <div><small>{t("FIRST DROP · CONCEPT PRICE", "EERSTE OPLAGE · CONCEPTPRIJS")}</small><strong>€29</strong></div>
              <a className="button dark-button" href="#drop">{t("Join the list", "Meld je aan")} <span>↗</span></a>
            </div>
            <p className="concept-note">{t("Product materials, final price and packaging are still in development.", "Productmaterialen, definitieve prijs en verpakking zijn nog in ontwikkeling.")}</p>
          </div>
        </div>
      </section>

      <section className="different section" id="different" aria-labelledby="different-title">
        <div className="shell">
          <p className="section-index dark-index"><span>05</span> {t("WHY GETOUT", "WAAROM GETOUT")}</p>
          <div className="different-heading" data-reveal>
            <div>
              <p className="kicker orange-kicker"><span /> {t("MORE THAN JUST A TAG", "MEER DAN ALLEEN EEN TAG")}</p>
              <h2 id="different-title">
                {isDutch ? <>Gemaakt voor het moment waarop je motivatie <em>nog slaapt.</em></> : <>Built for the moment when your motivation is <em>still asleep.</em></>}
              </h2>
            </div>
            <div className="engine-phone" aria-label={t("Concept screen of an active GetOut alarm", "Conceptscherm van een actieve GetOut-wekker")}>
              <div className="engine-top"><span>GETOUT</span><span>•••</span></div>
              <div className="engine-time"><small>{t("GOOD MORNING", "GOEDEMORGEN")}</small><strong>07:00</strong><span>{t("Wake-up session active", "Weksessie actief")}</span></div>
              <div className="engine-pulse"><i /><i /><i /><i /><i /><i /><i /></div>
              <div className="engine-action">{t("SCAN THE TAG TO STOP", "SCAN DE TAG OM TE STOPPEN")} <span>⌁</span></div>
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

          <p className="honesty-line">{t("Designed to prevent half-asleep dismissals, without making impossible claims about what a third-party iPhone app can block.", "Ontworpen om half slapend uitschakelen tegen te gaan, zonder onmogelijke beloftes over wat een externe app op iPhone kan blokkeren.")}</p>
        </div>
      </section>

      <section className="promise shell section" aria-labelledby="promise-title">
        <p className="section-index"><span>06</span> {t("THE GETOUT PROMISE", "DE GETOUT-BELOFTE")}</p>
        <div className="promise-inner" data-reveal>
          <span className="promise-sun" aria-hidden="true">◒</span>
          <h2 id="promise-title">{t("You do not need more motivation.", "Je hebt niet meer motivatie nodig.")}<br /><em>{t("You need less debate.", "Je hebt minder discussie nodig.")}</em></h2>
          <p>{t("For people who set their alarm with the best intentions and know themselves at 7:00 a.m. just a little too well.", "Voor mensen die hun wekker met goede bedoelingen zetten en zichzelf om 07:00 uur nét iets te goed kennen.")}</p>
          <small>{t("GETOUT · MORNING RULE № 01", "GETOUT · OCHTENDREGEL № 01")}</small>
        </div>
      </section>

      <section className="faq shell section" id="faq" aria-labelledby="faq-title">
        <p className="section-index"><span>07</span> {t("FREQUENTLY ASKED QUESTIONS", "VEELGESTELDE VRAGEN")}</p>
        <div className="faq-grid" data-reveal>
          <div>
            <h2 id="faq-title">{t("Before you", "Voordat je")}<br /><em>{t("set the alarm.", "de wekker zet.")}</em></h2>
            <p>{t("Straight answers about support, placement and how GetOut works.", "Eerlijke antwoorden over ondersteuning, plaatsing en hoe GetOut werkt.")}</p>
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
          <p className="kicker"><span /> {t("THE FIRST DROP", "DE EERSTE OPLAGE")}</p>
          <h2 id="drop-title">{t("Tomorrow morning", "Morgenochtend")}<br />{t("starts", "begint")} <em>{t("tonight.", "vanavond.")}</em></h2>
          <p>{t("Join for launch news, app access and the first drop of the official GetOut tag.", "Meld je aan voor nieuws over de lancering, toegang tot de app en de eerste oplage van de officiële GetOut-tag.")}</p>
          <SignupForm locale={locale} />
          <small>{t("NO FAKE COUNTDOWN. NO SPAM. JUST GETOUT NEWS.", "GEEN NEPPE AFTELKLOK. GEEN SPAM. ALLEEN GETOUT-NIEUWS.")}</small>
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
            <p>{t("The alarm for iPhone", "De wekker voor iPhone")}<br />{t("that you stop from across the room.", "die je aan de andere kant van de kamer stopt.")}</p>
          </div>
          <div className="footer-links">
            <div><strong>PRODUCT</strong><a href="#how">{t("How it works", "Hoe het werkt")}</a><a href="#app">{t("Inside the app", "In de app")}</a><a href="#product">{t("GetOut tag", "GetOut-tag")}</a><a href="#different">{t("Why GetOut", "Waarom GetOut")}</a></div>
            <div><strong>HELP</strong><a href="#faq">FAQ</a><a href="#drop">{t("First drop", "Eerste oplage")}</a><a href="/admin">Dashboard</a><a href="#top">{t("Back to top", "Terug naar boven")}</a></div>
            <div><strong>CONTACT</strong><a href={isDutch ? "/nl/contact" : "/contact"}>{t("Contact us", "Neem contact op")}</a><a href="#faq">{t("Frequently asked questions", "Veelgestelde vragen")}</a></div>
          </div>
        </div>
        <div className="shell footer-bottom">
          <span>© 2026 GETOUT</span><span>TAPTOWAKE.COM</span><span>AMSTERDAM, NL</span>
        </div>
      </footer>
    </main>
  );
}
