"use client";

import { useEffect, useState } from "react";

const demoStages = {
  en: [
    { label: "Alarm set", time: "07:00", status: "Ready for tomorrow morning", action: "START THE ALARM" },
    { label: "Alarm active", time: "07:00", status: "The tag is 24 steps away", action: "WALK TO THE TAG" },
    { label: "Tag found", time: "24", status: "Hold your iPhone near the GetOut tag", action: "SCAN THE GETOUT TAG" },
    { label: "Wake-up complete", time: "✓", status: "You are out of bed. Good morning.", action: "TRY AGAIN" },
  ],
  nl: [
    { label: "Wekker gezet", time: "07:00", status: "Klaar voor morgenochtend", action: "START DE WEKKER" },
    { label: "Wekker actief", time: "07:00", status: "De tag hangt 24 stappen verderop", action: "LOOP NAAR DE TAG" },
    { label: "Tag gevonden", time: "24", status: "Houd je iPhone bij de GetOut-tag", action: "SCAN DE GETOUT-TAG" },
    { label: "Weksessie afgerond", time: "✓", status: "Je bent uit bed. Goedemorgen.", action: "NOG EEN KEER" },
  ],
};

export function SiteInteractions() {
  useEffect(() => {
    const root = document.documentElement;
    const reducedMotion = window.matchMedia(
      "(prefers-reduced-motion: reduce)",
    ).matches;
    const revealElements = Array.from(
      document.querySelectorAll<HTMLElement>("[data-reveal]"),
    );

    root.classList.add("interactions-ready");

    const updateScrollProgress = () => {
      const scrollable = document.documentElement.scrollHeight - window.innerHeight;
      const progress = scrollable > 0 ? window.scrollY / scrollable : 0;
      root.style.setProperty("--scroll-progress", String(progress));
    };

    updateScrollProgress();
    window.addEventListener("scroll", updateScrollProgress, { passive: true });
    window.addEventListener("resize", updateScrollProgress);

    let revealObserver: IntersectionObserver | undefined;

    if (reducedMotion) {
      revealElements.forEach((element) => element.classList.add("is-visible"));
    } else {
      revealObserver = new IntersectionObserver(
        (entries) => {
          entries.forEach((entry) => {
            if (entry.isIntersecting) {
              entry.target.classList.add("is-visible");
              revealObserver?.unobserve(entry.target);
            }
          });
        },
        { rootMargin: "0px 0px -8%", threshold: 0.12 },
      );

      revealElements.forEach((element) => revealObserver?.observe(element));
    }

    const sectionIds = ["how", "app", "product", "different", "faq", "drop"];
    const navigationLinks = Array.from(
      document.querySelectorAll<HTMLAnchorElement>(".nav-links a[href^='#']"),
    );
    const sectionObserver = new IntersectionObserver(
      (entries) => {
        const visible = entries
          .filter((entry) => entry.isIntersecting)
          .sort((a, b) => b.intersectionRatio - a.intersectionRatio)[0];

        if (!visible) return;

        navigationLinks.forEach((link) => {
          if (link.getAttribute("href") === `#${visible.target.id}`) {
            link.setAttribute("aria-current", "location");
          } else {
            link.removeAttribute("aria-current");
          }
        });
      },
      { rootMargin: "-20% 0px -60%", threshold: [0.05, 0.25, 0.5] },
    );

    sectionIds.forEach((id) => {
      const section = document.getElementById(id);
      if (section) sectionObserver.observe(section);
    });

    const heroMedia = document.querySelector<HTMLElement>(".hero-media");
    const moveHeroMedia = (event: PointerEvent) => {
      if (!heroMedia || reducedMotion) return;
      const bounds = heroMedia.getBoundingClientRect();
      const x = (event.clientX - bounds.left) / bounds.width;
      const y = (event.clientY - bounds.top) / bounds.height;
      heroMedia.style.setProperty("--pointer-x", `${x * 100}%`);
      heroMedia.style.setProperty("--pointer-y", `${y * 100}%`);
      heroMedia.style.setProperty("--media-x", `${(x - 0.5) * 12}px`);
      heroMedia.style.setProperty("--media-y", `${(y - 0.5) * 12}px`);
    };
    const resetHeroMedia = () => {
      heroMedia?.style.setProperty("--pointer-x", "50%");
      heroMedia?.style.setProperty("--pointer-y", "50%");
      heroMedia?.style.setProperty("--media-x", "0px");
      heroMedia?.style.setProperty("--media-y", "0px");
    };

    heroMedia?.addEventListener("pointermove", moveHeroMedia);
    heroMedia?.addEventListener("pointerleave", resetHeroMedia);

    return () => {
      window.removeEventListener("scroll", updateScrollProgress);
      window.removeEventListener("resize", updateScrollProgress);
      revealObserver?.disconnect();
      sectionObserver.disconnect();
      heroMedia?.removeEventListener("pointermove", moveHeroMedia);
      heroMedia?.removeEventListener("pointerleave", resetHeroMedia);
      root.classList.remove("interactions-ready");
      root.style.removeProperty("--scroll-progress");
    };
  }, []);

  return <div className="scroll-progress" aria-hidden="true" />;
}

export function AlarmDemo({ locale }: { locale: "en" | "nl" }) {
  const [stage, setStage] = useState(0);
  const stages = demoStages[locale];
  const current = stages[stage];
  const isDutch = locale === "nl";
  const isComplete = stage === stages.length - 1;

  function advance() {
    setStage((currentStage) =>
      currentStage === stages.length - 1 ? 0 : currentStage + 1,
    );
  }

  return (
    <div className="alarm-demo" data-state={stage} data-reveal>
      <div className="alarm-demo-copy">
        <p>{isDutch ? "PROBEER HET ZELF" : "TRY IT YOURSELF"}</p>
        <h3>{isDutch ? "Van wekker naar" : "From alarm to"} <em>{isDutch ? "wakker." : "awake."}</em></h3>
        <span>
          {isDutch
            ? "Klik door de ochtend heen en ervaar waarom een uitknop buiten handbereik verschil maakt."
            : "Click through the morning and discover why an off switch beyond arm’s reach makes a difference."}
        </span>
        <div className="alarm-demo-steps" aria-label={isDutch ? "Voortgang van de demo" : "Demo progress"}>
          {stages.map((item, index) => (
            <button
              type="button"
              key={item.label}
              className={index === stage ? "is-active" : undefined}
              onClick={() => setStage(index)}
              aria-label={`${isDutch ? "Ga naar stap" : "Go to step"} ${index + 1}: ${item.label}`}
              aria-pressed={index === stage}
            >
              <span>{String(index + 1).padStart(2, "0")}</span>
              {item.label}
            </button>
          ))}
        </div>
      </div>

      <div className="alarm-demo-screen" aria-live="polite">
        <div className="demo-screen-top">
          <span>GETOUT</span>
          <i className={isComplete ? "is-complete" : undefined} />
        </div>
        <div className="demo-screen-time">
          <small>{current.label}</small>
          <strong>{current.time}</strong>
          <p>{current.status}</p>
        </div>
        <div className="demo-signal" aria-hidden="true">
          <i /><i /><i /><i /><i /><i /><i />
        </div>
        <button type="button" onClick={advance}>
          {current.action} <span aria-hidden="true">↗</span>
        </button>
      </div>
    </div>
  );
}
