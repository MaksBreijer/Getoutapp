export default function Home() {
  const supabaseConfigured = Boolean(
    process.env.NEXT_PUBLIC_SUPABASE_URL &&
      (process.env.NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY ||
        process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY),
  );

  const steps = [
    {
      name: "GitHub",
      description: "De codebasis is klaar om in een repository te plaatsen.",
      ready: true,
    },
    {
      name: "Supabase",
      description: supabaseConfigured
        ? "De publieke projectgegevens zijn ingesteld."
        : "Voeg straks de project-URL en publishable key toe.",
      ready: supabaseConfigured,
    },
    {
      name: "Vercel",
      description: process.env.VERCEL
        ? "Deze website draait op Vercel."
        : "Koppel straks de GitHub-repository aan Vercel.",
      ready: Boolean(process.env.VERCEL),
    },
  ];

  return (
    <div className="min-h-screen bg-slate-950 px-6 py-16 text-slate-100">
      <main className="mx-auto max-w-4xl">
        <p className="mb-5 text-sm font-semibold uppercase tracking-[0.22em] text-emerald-400">
          Technische basis
        </p>
        <h1 className="max-w-3xl text-4xl font-semibold tracking-tight sm:text-6xl">
          Klaar om de echte website te bouwen.
        </h1>
        <p className="mt-6 max-w-2xl text-lg leading-8 text-slate-300">
          Next.js en Supabase zijn voorbereid. Zodra de accounts zijn gekoppeld,
          kan iedere wijziging automatisch via Vercel worden gepubliceerd.
        </p>

        <section
          className="mt-12 grid gap-4 md:grid-cols-3"
          aria-label="Installatiestatus"
        >
          {steps.map((step) => (
            <article
              key={step.name}
              className="rounded-2xl border border-white/10 bg-white/5 p-6"
            >
              <div className="flex items-center justify-between gap-4">
                <h2 className="text-xl font-semibold">{step.name}</h2>
                <span
                  className={
                    step.ready
                      ? "rounded-full bg-emerald-400/15 px-3 py-1 text-xs font-medium text-emerald-300"
                      : "rounded-full bg-amber-400/15 px-3 py-1 text-xs font-medium text-amber-300"
                  }
                >
                  {step.ready ? "Klaar" : "Nog koppelen"}
                </span>
              </div>
              <p className="mt-4 leading-7 text-slate-400">{step.description}</p>
            </article>
          ))}
        </section>
      </main>
    </div>
  );
}
