import type { Metadata } from "next";
import Image from "next/image";
import Link from "next/link";

import { requireAdmin } from "@/lib/admin";
import { getNewsletterContacts } from "@/lib/resend/newsletter";

import { logout, updateMessageStatus } from "./actions";
import styles from "./admin.module.css";

export const metadata: Metadata = {
  title: "Dashboard",
  robots: { index: false, follow: false },
};

const dateFormatter = new Intl.DateTimeFormat("nl-NL", {
  dateStyle: "medium",
  timeStyle: "short",
  timeZone: "Europe/Amsterdam",
});

const moneyFormatter = new Intl.NumberFormat("nl-NL", {
  style: "currency",
  currency: "EUR",
});

const messageStatusLabels: Record<string, string> = {
  new: "nieuw",
  read: "gelezen",
  replied: "beantwoord",
  archived: "gearchiveerd",
};

const orderStatusLabels: Record<string, string> = {
  open: "open",
  pending: "in behandeling",
  authorized: "goedgekeurd",
  paid: "betaald",
  failed: "mislukt",
  canceled: "geannuleerd",
  expired: "verlopen",
  refunded: "terugbetaald",
  charged_back: "teruggeboekt",
};

function formatDate(value: string) {
  return dateFormatter.format(new Date(value));
}

export default async function AdminPage() {
  const { supabase, user } = await requireAdmin();

  const [signupsResult, messagesResult, newMessagesResult, ordersResult, paidOrdersResult, newsletter] =
    await Promise.all([
      supabase
        .from("waitlist_signups")
        .select("id,email,created_at,marketing_consent_at", { count: "exact" })
        .order("created_at", { ascending: false })
        .limit(50),
      supabase
        .from("contact_messages")
        .select("id,name,email,subject,message,status,created_at", { count: "exact" })
        .order("created_at", { ascending: false })
        .limit(50),
      supabase
        .from("contact_messages")
        .select("id", { count: "exact", head: true })
        .eq("status", "new"),
      supabase
        .from("orders")
        .select("id,mollie_payment_id,email,amount_cents,currency,status,description,created_at", { count: "exact" })
        .order("created_at", { ascending: false })
        .limit(50),
      supabase.from("orders").select("amount_cents").eq("status", "paid"),
      getNewsletterContacts(),
    ]);

  const queryError =
    signupsResult.error ??
    messagesResult.error ??
    newMessagesResult.error ??
    ordersResult.error ??
    paidOrdersResult.error;

  if (queryError) {
    console.error("[admin] Dashboard query failed", { code: queryError.code });
  }

  const signups = signupsResult.data ?? [];
  const messages = messagesResult.data ?? [];
  const orders = ordersResult.data ?? [];
  const paidOrders = paidOrdersResult.data ?? [];
  const revenueCents = paidOrders.reduce(
    (total, order) => total + Number(order.amount_cents),
    0,
  );
  const newMessages = newMessagesResult.count ?? 0;
  const mollieConfigured = Boolean(
    process.env.MOLLIE_API_KEY && process.env.SUPABASE_SECRET_KEY,
  );

  return (
    <main className={styles.dashboardPage} lang="nl">
      <header className={styles.dashboardHeader}>
        <Link className={styles.dashboardBrand} href="/">
          <Image src="/getout-logo.png" alt="GetOut" width={48} height={48} />
          <span>GETOUT <small>BEHEER</small></span>
        </Link>
        <div className={styles.accountBlock}>
          <span>{user.email}</span>
          <form action={logout}><button type="submit">Uitloggen</button></form>
        </div>
      </header>

      <div className={styles.dashboardShell}>
        <section className={styles.dashboardIntro}>
          <div>
            <p className={styles.eyebrow}>LIVE OVERZICHT</p>
            <h1>Goedemorgen.</h1>
          </div>
          <p>Inschrijvingen, berichten en betalingen van GetOut op één plek.</p>
        </section>

        {queryError ? (
          <p className={styles.dashboardError}>
            Niet alle gegevens konden worden geladen. Vernieuw de pagina.
          </p>
        ) : null}

        <section className={styles.statsGrid} aria-label="Samenvatting">
          <article><span>INSCHRIJVINGEN</span><strong>{signupsResult.count ?? signups.length}</strong><small>Eerste oplage</small></article>
          <article><span>NIEUWE BERICHTEN</span><strong>{newMessages}</strong><small>{messagesResult.count ?? messages.length} totaal</small></article>
          <article><span>BETAALDE ORDERS</span><strong>{paidOrders.length}</strong><small>{ordersResult.count ?? orders.length} totaal</small></article>
          <article className={styles.orangeStat}><span>OMZET</span><strong>{moneyFormatter.format(revenueCents / 100)}</strong><small>Betaalde Mollie-orders</small></article>
        </section>

        <section className={styles.integrationGrid}>
          <article>
            <div><i className={styles.onlineDot} /><span>SUPABASE</span></div>
            <strong>Verbonden</strong>
            <p>Contacten, inschrijvingen en orders worden veilig opgeslagen.</p>
          </article>
          <article>
            <div><i className={newsletter.configured ? styles.onlineDot : styles.waitingDot} /><span>RESEND</span></div>
            <strong>{newsletter.configured ? `${newsletter.contacts.length} mailcontacten` : "Segment nog koppelen"}</strong>
            <p>Maak en verstuur nieuwsbrieven via de veilige Resend-editor.</p>
            <a href="https://resend.com/broadcasts" target="_blank" rel="noreferrer">Open Resend ↗</a>
          </article>
          <article>
            <div><i className={mollieConfigured ? styles.onlineDot : styles.waitingDot} /><span>MOLLIE</span></div>
            <strong>{mollieConfigured ? "Klaar voor betalingsupdates" : "Wacht op koppeling"}</strong>
            <p>{mollieConfigured ? "Betalingen worden door Mollie gecontroleerd." : "Voeg later de live-sleutel van Mollie en de definitieve prijs toe."}</p>
            <a href="https://my.mollie.com/dashboard" target="_blank" rel="noreferrer">Open Mollie ↗</a>
          </article>
        </section>

        <section className={styles.panel}>
          <div className={styles.panelHeader}>
            <div><p className={styles.eyebrow}>CONTACT</p><h2>Berichten</h2></div>
            <Link href="/contact" target="_blank">Open formulier ↗</Link>
          </div>
          {messages.length === 0 ? (
            <p className={styles.emptyState}>Nog geen contactberichten.</p>
          ) : (
            <div className={styles.messageList}>
              {messages.map((message) => (
                <article key={message.id} className={styles.messageCard}>
                  <div className={styles.messageTop}>
                    <div><strong>{message.subject}</strong><span>{message.name} · <a href={`mailto:${message.email}`}>{message.email}</a></span></div>
                    <time>{formatDate(message.created_at)}</time>
                  </div>
                  <p>{message.message}</p>
                  <div className={styles.messageActions}>
                    <span data-status={message.status}>{messageStatusLabels[message.status] ?? message.status}</span>
                    <a href={`mailto:${message.email}?subject=${encodeURIComponent(`Re: ${message.subject}`)}`}>Beantwoorden</a>
                    {message.status !== "replied" ? (
                      <form action={updateMessageStatus}>
                        <input type="hidden" name="id" value={message.id} />
                        <input type="hidden" name="status" value="replied" />
                        <button type="submit">Markeer beantwoord</button>
                      </form>
                    ) : null}
                  </div>
                </article>
              ))}
            </div>
          )}
        </section>

        <div className={styles.twoColumnPanels}>
          <section className={styles.panel}>
            <div className={styles.panelHeader}>
              <div><p className={styles.eyebrow}>EERSTE OPLAGE</p><h2>Inschrijvingen</h2></div>
              <a href="https://resend.com/broadcasts" target="_blank" rel="noreferrer">Nieuwe mail ↗</a>
            </div>
            {signups.length === 0 ? <p className={styles.emptyState}>Nog geen inschrijvingen.</p> : (
              <div className={styles.compactList}>
                {signups.map((signup) => (
                  <div key={signup.id}><a href={`mailto:${signup.email}`}>{signup.email}</a><time>{formatDate(signup.created_at)}</time></div>
                ))}
              </div>
            )}
          </section>

          <section className={styles.panel}>
            <div className={styles.panelHeader}>
              <div><p className={styles.eyebrow}>VERKOOP</p><h2>Mollie-orders</h2></div>
              <a href="https://my.mollie.com/dashboard" target="_blank" rel="noreferrer">Mollie ↗</a>
            </div>
            {orders.length === 0 ? <p className={styles.emptyState}>Nog geen orders. De checkout is nog niet geactiveerd.</p> : (
              <div className={styles.compactList}>
                {orders.map((order) => (
                  <div key={order.id}>
                    <span><strong>{order.description}</strong><small>{order.email ?? order.mollie_payment_id}</small></span>
                    <span><strong>{moneyFormatter.format(Number(order.amount_cents) / 100)}</strong><small>{orderStatusLabels[order.status] ?? order.status}</small></span>
                  </div>
                ))}
              </div>
            )}
          </section>
        </div>
      </div>
    </main>
  );
}
