"use client";

import Image from "next/image";
import { useState } from "react";

const screens = {
  en: [
    { image: "/app-preview/morning-calculator.jpg", title: "See what your mornings are worth", description: "Choose how many minutes you usually lose after your alarm. GetOut turns that habit into hours and days you can win back.", alt: "GetOut app screen calculating how much morning time a user can reclaim" },
    { image: "/app-preview/tag-paired.jpg", title: "Pair your wake-up key", description: "Connect the GetOut tag once and place it away from your bed. From then on, that physical spot becomes the end of your alarm.", alt: "GetOut app confirmation that the wake-up tag has been paired" },
    { image: "/app-preview/volume-check.jpg", title: "Check the settings that matter", description: "A short checklist helps you set the right iPhone alarm volume before creating your first alarm.", alt: "GetOut app screen explaining the recommended iPhone volume settings" },
    { image: "/app-preview/dashboard.jpg", title: "Your mornings in one place", description: "See your clean-wake streak, reclaimed time and alarms in one calm overview.", alt: "GetOut app dashboard with morning statistics and alarms" },
    { image: "/app-preview/new-alarm.jpg", title: "Create an alarm your way", description: "Choose the time, label, repeat days and sound in a familiar alarm setup.", alt: "GetOut app screen for creating a new alarm" },
    { image: "/app-preview/alarm-set.jpg", title: "Go to sleep with the route decided", description: "Your alarm is ready. In the morning, the GetOut tag—not sleepy willpower—finishes the wake-up.", alt: "GetOut app dashboard showing a seven o'clock alarm switched on" },
  ],
  nl: [
    { image: "/app-preview/morning-calculator.jpg", title: "Zie wat jouw ochtenden waard zijn", description: "Kies hoeveel minuten je normaal na je wekker verliest. GetOut rekent dat om naar uren en dagen die je kunt terugwinnen.", alt: "GetOut-app berekent hoeveel ochtendtijd een gebruiker kan terugwinnen" },
    { image: "/app-preview/tag-paired.jpg", title: "Koppel je sleutel tot opstaan", description: "Koppel de GetOut-tag één keer en plaats hem ver van je bed. Vanaf dat moment wordt die fysieke plek het einde van je wekker.", alt: "Bevestiging in de GetOut-app dat de wekker-tag is gekoppeld" },
    { image: "/app-preview/volume-check.jpg", title: "Controleer de instellingen die tellen", description: "Een korte checklist helpt je het juiste wekkervolume op je iPhone in te stellen voordat je je eerste wekker maakt.", alt: "GetOut-app legt de aanbevolen volume-instellingen op iPhone uit" },
    { image: "/app-preview/dashboard.jpg", title: "Je ochtenden op één plek", description: "Bekijk je reeks goede ochtenden, teruggewonnen tijd en wekkers in één rustig overzicht.", alt: "Dashboard van de GetOut-app met ochtendstatistieken en wekkers" },
    { image: "/app-preview/new-alarm.jpg", title: "Maak de wekker op jouw manier", description: "Kies de tijd, naam, herhaaldagen en het geluid in een vertrouwde wekkerinstelling.", alt: "Scherm in de GetOut-app voor het instellen van een nieuwe wekker" },
    { image: "/app-preview/alarm-set.jpg", title: "Ga slapen met een vaste route", description: "Je wekker staat klaar. Morgenochtend rondt de GetOut-tag het opstaan af—niet je slaperige wilskracht.", alt: "Dashboard van de GetOut-app met een ingeschakelde wekker om zeven uur" },
  ],
};

export function AppPreview({ locale }: { locale: "en" | "nl" }) {
  const [active, setActive] = useState(0);
  const isDutch = locale === "nl";
  const items = screens[locale];
  const current = items[active];

  function move(direction: -1 | 1) {
    setActive((index) => (index + direction + items.length) % items.length);
  }

  return (
    <div className="app-preview" data-reveal>
      <div className="app-preview-visual">
        <div className="app-phone-frame">
          <div className="app-phone-speaker" aria-hidden="true" />
          <Image key={current.image} src={current.image} alt={current.alt} fill sizes="(max-width: 760px) 78vw, 380px" />
        </div>
        <div className="app-preview-badge"><span>{String(active + 1).padStart(2, "0")}</span>{isDutch ? "ECHT APP-SCHERM" : "REAL APP SCREEN"}</div>
      </div>

      <div className="app-preview-copy">
        <p>{isDutch ? "KLIK DOOR DE APP" : "CLICK THROUGH THE APP"}</p>
        <div className="app-preview-description" aria-live="polite">
          <span>{isDutch ? "SCHERM" : "SCREEN"} {String(active + 1).padStart(2, "0")} / {String(items.length).padStart(2, "0")}</span>
          <h3>{current.title}</h3>
          <p>{current.description}</p>
        </div>

        <div className="app-preview-tabs" aria-label={isDutch ? "Schermen van de GetOut-app" : "GetOut app screens"}>
          {items.map((item, index) => (
            <button type="button" key={item.image} aria-pressed={index === active} className={index === active ? "is-active" : undefined} onClick={() => setActive(index)}>
              <span>{String(index + 1).padStart(2, "0")}</span>{item.title}
            </button>
          ))}
        </div>

        <div className="app-preview-controls">
          <button type="button" onClick={() => move(-1)} aria-label={isDutch ? "Vorig app-scherm" : "Previous app screen"}>←</button>
          <div aria-hidden="true"><span style={{ width: `${((active + 1) / items.length) * 100}%` }} /></div>
          <button type="button" onClick={() => move(1)} aria-label={isDutch ? "Volgend app-scherm" : "Next app screen"}>→</button>
        </div>
      </div>
    </div>
  );
}
