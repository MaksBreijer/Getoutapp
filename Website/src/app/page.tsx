import type { Metadata } from "next";
import Image from "next/image";
import { SignupForm } from "./signup-form";

export const metadata: Metadata = {
  title: "GetOut — Your alarm’s off switch lives somewhere else",
  description:
    "GetOut is the iPhone alarm that keeps your wake-up active until you scan a paired NFC tag away from bed.",
};

const steps = [
  {
    number: "01",
    verb: "Set it",
    title: "Set your alarm",
    copy: "Choose your time, sound, and schedule in the GetOut app before bed.",
    glyph: "07:00",
  },
  {
    number: "02",
    verb: "Place it",
    title: "Put the tag elsewhere",
    copy: "Mount it by the bathroom mirror, coffee machine, or wherever your day should begin.",
    glyph: "24 STEPS",
  },
  {
    number: "03",
    verb: "Scan it",
    title: "Finish your wake-up",
    copy: "Walk over and scan the paired tag. By the time the session ends, you are already up.",
    glyph: "TAP",
  },
];

const engineering = [
  {
    number: "01",
    title: "Native iPhone alarms",
    copy: "Built on Apple’s alarm system so alerts can cut through Silent mode and Focus.",
  },
  {
    number: "02",
    title: "Backup coverage",
    copy: "A stopped alert does not automatically mean the wake-up is complete.",
  },
  {
    number: "03",
    title: "Strict Mode",
    copy: "Protect armed alarms from half-asleep edits, disabling, or deletion inside the app.",
  },
  {
    number: "04",
    title: "Focus Block",
    copy: "Optionally keep distracting apps shielded through your first waking minutes.",
  },
];

export default function Home() {
  return (
    <main id="top">
      <div className="announcement">
        <span>THE FOUNDING DROP IS COMING</span>
        <i />
        <span>BUILT FOR IPHONE</span>
        <i />
        <span>NO SUBSCRIPTION PLANNED</span>
      </div>

      <header className="header-wrap">
        <nav className="pill-nav shell" aria-label="Primary navigation">
          <a className="brand" href="#top" aria-label="GetOut home">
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
            <a href="#how">How it works</a>
            <a href="#product">GetOut Tag</a>
            <a href="#different">Why GetOut</a>
            <a href="#faq">FAQ</a>
          </div>

          <a className="nav-cta" href="#drop">Join the drop <span>↗</span></a>
        </nav>
      </header>

      <section className="hero shell" aria-labelledby="hero-title">
        <div className="hero-copy">
          <p className="kicker"><span /> THE PHYSICAL ALARM FOR IPHONE</p>
          <h1 id="hero-title">Your alarm’s <em>off switch</em> lives somewhere else.</h1>
          <p className="hero-lede">
            GetOut keeps your wake-up active until you walk to a paired tag and scan it. No puzzle in bed. No sleepy negotiation. Just feet on the floor.
          </p>
          <div className="hero-actions">
            <a className="button primary-button" href="#drop">Join the first drop <span>↗</span></a>
            <a className="watch-link" href="#how"><span aria-hidden="true">▶</span> See how it works</a>
          </div>
          <div className="hero-trust">
            <div><strong>iOS 26+</strong><small>NATIVE IPHONE APP</small></div>
            <div><strong>NFC</strong><small>PHYSICAL WAKE-UP KEY</small></div>
            <div><strong>1×</strong><small>BUY ONCE CONCEPT</small></div>
          </div>
        </div>

        <div className="hero-media">
          <Image
            src="/getout-hero-mockup-v2.png"
            alt="An iPhone scanning an orange GetOut Tag mounted beside a bathroom sink"
            fill
            priority
            sizes="(max-width: 1060px) 100vw, 57vw"
          />
          <div className="media-badge badge-top"><span>01</span> PLACE IT FAR FROM BED</div>
          <div className="media-badge badge-bottom"><span>02</span> SCAN TO FINISH</div>
          <div className="hero-corner-mark" aria-hidden="true">GO</div>
        </div>
      </section>

      <section className="benefit-ribbon" aria-label="GetOut benefits">
        <div>
          <span>SET IT</span><b>✦</b><span>PLACE IT</span><b>✦</b><span>SCAN IT</span><b>✦</b><span>YOU’RE UP</span><b>✦</b>
          <span>SET IT</span><b>✦</b><span>PLACE IT</span><b>✦</b><span>SCAN IT</span><b>✦</b><span>YOU’RE UP</span><b>✦</b>
        </div>
      </section>

      <section className="manifesto shell section" aria-labelledby="manifesto-title">
        <p className="section-index"><span>01</span> THE PROBLEM</p>
        <div className="manifesto-grid">
          <h2 id="manifesto-title">Willpower is a terrible <em>alarm feature.</em></h2>
          <div className="manifesto-copy">
            <p>Your evening self genuinely wants to get up. Your morning self is half asleep, holding the off button, and remarkably good at making excuses.</p>
            <p>GetOut moves that decision out of bed. The physical tag becomes the end of the alarm and the beginning of your morning.</p>
          </div>
        </div>

        <div className="choice-grid">
          <article className="choice-card muted-choice">
            <div className="choice-head"><span>ORDINARY ALARM</span><b>TOO EASY</b></div>
            <strong className="choice-time">07:00</strong>
            <div className="ordinary-stop"><span>STOP</span><small>ONE TAP FROM BED</small></div>
            <p>Decision made while half asleep.<br />Morning postponed again.</p>
          </article>
          <article className="choice-card getout-choice">
            <div className="choice-head"><span>GETOUT</span><b>PHYSICAL FINISH</b></div>
            <strong className="choice-time">07:00</strong>
            <div className="distance-line"><i /><span>BED</span><em>24 STEPS</em><span>TAG</span><i /></div>
            <div className="getout-stop"><span>SCAN TAG</span><small>IN THE BATHROOM</small></div>
            <p>Decision made the night before.<br />Morning already in motion.</p>
          </article>
        </div>
      </section>

      <section className="how section" id="how" aria-labelledby="how-title">
        <div className="shell">
          <p className="section-index dark-index"><span>02</span> HOW IT WORKS</p>
          <div className="how-heading">
            <h2 id="how-title">Three steps.<br /><em>Zero debates.</em></h2>
            <p>Set the system up once. When the alarm rings, the route out of bed has already been decided.</p>
          </div>

          <div className="steps">
            {steps.map((step) => (
              <article className="step-card" key={step.number}>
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
        <p className="section-index"><span>03</span> THE GETOUT TAG</p>
        <div className="product-grid">
          <div className="product-image-wrap">
            <Image
              src="/getout-tag-mockup-v2.png"
              alt="A studio product mockup of the orange GetOut NFC Tag, mounting pad, and cream packaging"
              fill
              sizes="(max-width: 760px) 100vw, 53vw"
            />
            <div className="product-note note-material"><span>01</span> MATTE SOFT-TOUCH CONCEPT</div>
            <div className="product-note note-mount"><span>02</span> REMOVABLE MOUNT</div>
          </div>

          <div className="product-panel">
            <p className="kicker"><span /> A SMALL OBJECT WITH ONE JOB</p>
            <h2 id="product-title">Put the off switch <em>where you want to wake up.</em></h2>
            <p className="product-lede">Pair the tag once, give it a permanent home, and let physical distance do what motivation cannot.</p>

            <div className="included-list">
              <div><span>✓</span><p><strong>Official GetOut Tag</strong><small>Concept: 40 mm, battery-free NFC</small></p></div>
              <div><span>✓</span><p><strong>Mounting pad</strong><small>For a bathroom, kitchen, or hallway</small></p></div>
              <div><span>✓</span><p><strong>GetOut app access</strong><small>Designed as a one-time purchase</small></p></div>
            </div>

            <div className="offer-card">
              <div><small>FOUNDING DROP · CONCEPT PRICE</small><strong>€29</strong></div>
              <a className="button dark-button" href="#drop">Join the first drop <span>↗</span></a>
            </div>
            <p className="concept-note">Product materials, final price, and packaging are still being developed.</p>
          </div>
        </div>
      </section>

      <section className="different section" id="different" aria-labelledby="different-title">
        <div className="shell">
          <p className="section-index dark-index"><span>04</span> WHY GETOUT</p>
          <div className="different-heading">
            <div>
              <p className="kicker orange-kicker"><span /> MORE THAN AN NFC BRICK</p>
              <h2 id="different-title">Built for the moment your motivation is <em>still asleep.</em></h2>
            </div>
            <div className="engine-phone" aria-label="GetOut active alarm concept screen">
              <div className="engine-top"><span>GETOUT</span><span>•••</span></div>
              <div className="engine-time"><small>GOOD MORNING</small><strong>07:00</strong><span>Wake-up active</span></div>
              <div className="engine-pulse"><i /><i /><i /><i /><i /><i /><i /></div>
              <div className="engine-action">SCAN TAG TO FINISH <span>⌁</span></div>
            </div>
          </div>

          <div className="engineering-grid">
            {engineering.map((feature) => (
              <article key={feature.number}>
                <span>{feature.number}</span>
                <h3>{feature.title}</h3>
                <p>{feature.copy}</p>
              </article>
            ))}
          </div>

          <p className="honesty-line">Designed to resist casual dismissal—not to make impossible promises about device-owner or iOS-level actions.</p>
        </div>
      </section>

      <section className="promise shell section" aria-labelledby="promise-title">
        <p className="section-index"><span>05</span> THE GETOUT PROMISE</p>
        <div className="promise-inner">
          <span className="promise-sun" aria-hidden="true">◒</span>
          <h2 id="promise-title">You don’t need more motivation.<br /><em>You need fewer negotiations.</em></h2>
          <p>Built for people who mean it when they set an alarm—and know better than to trust themselves at 7:00.</p>
          <small>NO SNOOZE CLUB · RULE № 01</small>
        </div>
      </section>

      <section className="faq shell section" id="faq" aria-labelledby="faq-title">
        <p className="section-index"><span>06</span> QUESTIONS, ANSWERED</p>
        <div className="faq-grid">
          <div>
            <h2 id="faq-title">Before you<br /><em>set the alarm.</em></h2>
            <p>The honest answers about compatibility, placement, and how GetOut works.</p>
          </div>
          <div className="faq-list">
            <details>
              <summary>Do I need the official GetOut Tag?<span>+</span></summary>
              <p>GetOut is designed to work with supported NFC tags. The official tag is the tested, branded, ready-to-mount option for the simplest setup.</p>
            </details>
            <details>
              <summary>Where should I place it?<span>+</span></summary>
              <p>Choose somewhere that begins your routine: beside the bathroom mirror, on the refrigerator, or near the coffee setup. The important part is keeping it away from bed.</p>
            </details>
            <details>
              <summary>Does it work on Android?<span>+</span></summary>
              <p>The first version is built for a physical iPhone running iOS 26 or newer. Android is not currently supported.</p>
            </details>
            <details>
              <summary>Is it literally impossible to stop?<span>+</span></summary>
              <p>No third-party iPhone app can prevent power-off, deletion, permission changes, or other device-owner actions. GetOut is built to resist casual half-asleep dismissal and keep the wake-up active until the paired tag is verified.</p>
            </details>
            <details>
              <summary>What does the app store from my tag?<span>+</span></summary>
              <p>GetOut stores a one-way fingerprint of the tag identifier—not its raw identifier or personal information.</p>
            </details>
          </div>
        </div>
      </section>

      <section className="drop" id="drop" aria-labelledby="drop-title">
        <div className="drop-sun" aria-hidden="true" />
        <div className="shell drop-inner">
          <p className="kicker"><span /> THE FOUNDING DROP</p>
          <h2 id="drop-title">Tomorrow morning<br />starts <em>tonight.</em></h2>
          <p>Join the founding list for launch news, app access, and the first release of official GetOut Tags.</p>
          <SignupForm />
          <small>NO FAKE COUNTDOWN. NO SPAM. JUST GETOUT NEWS.</small>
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
            <p>The iPhone alarm<br />you finish across the room.</p>
          </div>
          <div className="footer-links">
            <div><strong>PRODUCT</strong><a href="#how">How it works</a><a href="#product">GetOut Tag</a><a href="#different">Why GetOut</a></div>
            <div><strong>HELP</strong><a href="#faq">FAQ</a><a href="#drop">Founding drop</a><a href="#top">Back to top</a></div>
            <div><strong>LEGAL</strong><a href="#top">Privacy</a><a href="#top">Terms</a><a href="/contact">Support</a></div>
          </div>
        </div>
        <div className="shell footer-bottom">
          <span>© 2026 GETOUT</span><span>NOSNOOZECLUB.COM</span><span>AMSTERDAM, NL</span>
        </div>
      </footer>
    </main>
  );
}
