import { createAdminClient } from "@/lib/supabase/admin";

export const runtime = "nodejs";

type MolliePayment = {
  id: string;
  status: "open" | "pending" | "authorized" | "paid" | "failed" | "canceled" | "expired";
  amount: { currency: string; value: string };
  amountRefunded?: { currency: string; value: string };
  description: string;
  paidAt?: string;
  createdAt: string;
  billingAddress?: { email?: string };
  metadata?: unknown;
};

function toCents(value: string) {
  if (!/^\d+\.\d{2}$/.test(value)) {
    throw new Error("Unexpected Mollie amount format");
  }

  const [euros, cents] = value.split(".");
  return Number(euros) * 100 + Number(cents);
}

async function readPaymentId(request: Request) {
  const contentType = request.headers.get("content-type") ?? "";

  if (contentType.includes("application/json")) {
    const body = (await request.json()) as { id?: unknown };
    return typeof body.id === "string" ? body.id : null;
  }

  const formData = await request.formData();
  const id = formData.get("id");
  return typeof id === "string" ? id : null;
}

export async function POST(request: Request) {
  const mollieApiKey = process.env.MOLLIE_API_KEY;

  if (!mollieApiKey || !process.env.SUPABASE_SECRET_KEY) {
    console.error("[mollie-webhook] Server credentials are missing");
    return new Response("Not configured", { status: 503 });
  }

  let paymentId: string | null = null;

  try {
    paymentId = await readPaymentId(request);
  } catch {
    return new Response("Invalid request", { status: 400 });
  }

  if (!paymentId || !/^tr_[a-zA-Z0-9]+$/.test(paymentId)) {
    return new Response("Invalid payment ID", { status: 400 });
  }

  const mollieResponse = await fetch(
    `https://api.mollie.com/v2/payments/${encodeURIComponent(paymentId)}`,
    {
      headers: { Authorization: `Bearer ${mollieApiKey}` },
      cache: "no-store",
    },
  );

  if (!mollieResponse.ok) {
    console.error("[mollie-webhook] Mollie lookup failed", {
      paymentId,
      status: mollieResponse.status,
    });
    return new Response("Payment lookup failed", { status: 502 });
  }

  const payment = (await mollieResponse.json()) as MolliePayment;
  const metadata =
    payment.metadata && typeof payment.metadata === "object"
      ? payment.metadata as Record<string, unknown>
      : {};
  const metadataEmail =
    typeof metadata.email === "string" ? metadata.email.trim().toLowerCase() : null;
  const email = payment.billingAddress?.email?.trim().toLowerCase() ?? metadataEmail;
  const refundedCents = payment.amountRefunded
    ? toCents(payment.amountRefunded.value)
    : 0;
  const status = refundedCents > 0 ? "refunded" : payment.status;
  const supabase = createAdminClient();
  const { error } = await supabase.from("orders").upsert(
    {
      mollie_payment_id: payment.id,
      email,
      amount_cents: toCents(payment.amount.value),
      currency: payment.amount.currency,
      status,
      description: payment.description,
      paid_at: payment.paidAt ?? null,
      metadata,
      created_at: payment.createdAt,
      updated_at: new Date().toISOString(),
    },
    { onConflict: "mollie_payment_id" },
  );

  if (error) {
    console.error("[mollie-webhook] Order upsert failed", { code: error.code });
    return new Response("Storage failed", { status: 500 });
  }

  return new Response("OK", { status: 200 });
}
