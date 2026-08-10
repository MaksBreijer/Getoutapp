import type { EmailOtpType } from "@supabase/supabase-js";
import { NextResponse } from "next/server";

import { isAdminEmail } from "@/lib/admin-config";
import { createClient } from "@/lib/supabase/server";

function safeNextPath(value: string | null) {
  return value?.startsWith("/") && !value.startsWith("//") ? value : "/admin";
}

export async function GET(request: Request) {
  const url = new URL(request.url);
  const code = url.searchParams.get("code");
  const tokenHash = url.searchParams.get("token_hash");
  const type = url.searchParams.get("type") as EmailOtpType | null;
  const next = safeNextPath(url.searchParams.get("next"));
  const supabase = await createClient();

  let authError = null;

  if (code) {
    ({ error: authError } = await supabase.auth.exchangeCodeForSession(code));
  } else if (tokenHash && type) {
    ({ error: authError } = await supabase.auth.verifyOtp({
      token_hash: tokenHash,
      type,
    }));
  } else {
    authError = new Error("Missing authentication token");
  }

  if (!authError) {
    const {
      data: { user },
    } = await supabase.auth.getUser();

    if (user && isAdminEmail(user.email)) {
      return NextResponse.redirect(new URL(next, url.origin));
    }

    await supabase.auth.signOut();
  }

  return NextResponse.redirect(
    new URL("/admin/login?error=link", url.origin),
  );
}
