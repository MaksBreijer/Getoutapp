"use server";

import { revalidatePath } from "next/cache";
import { redirect } from "next/navigation";

import { requireAdmin } from "@/lib/admin";
import { createClient } from "@/lib/supabase/server";

const messageStatuses = ["new", "read", "replied", "archived"] as const;

export async function logout() {
  const supabase = await createClient();
  await supabase.auth.signOut({ scope: "local" });
  redirect("/admin/login");
}

export async function updateMessageStatus(formData: FormData) {
  const id = formData.get("id");
  const status = formData.get("status");

  if (
    typeof id !== "string" ||
    !/^[0-9a-f]{8}-[0-9a-f]{4}-[1-5][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i.test(id) ||
    typeof status !== "string" ||
    !messageStatuses.includes(status as (typeof messageStatuses)[number])
  ) {
    return;
  }

  const { supabase } = await requireAdmin();
  const { error } = await supabase
    .from("contact_messages")
    .update({ status, updated_at: new Date().toISOString() })
    .eq("id", id);

  if (error) {
    console.error("[admin] Could not update message status", {
      code: error.code,
    });
    return;
  }

  revalidatePath("/admin");
}
