import "server-only";

import { redirect } from "next/navigation";

import { isAdminEmail } from "@/lib/admin-config";
import { createClient } from "@/lib/supabase/server";

export async function requireAdmin() {
  const supabase = await createClient();
  const {
    data: { user },
  } = await supabase.auth.getUser();

  if (!user || !isAdminEmail(user.email)) {
    redirect("/admin/login");
  }

  return { supabase, user };
}
