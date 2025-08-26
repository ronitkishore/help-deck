"use server";

import { revalidatePath } from "next/cache";
import { createClient } from "@/lib/supabase/server";

export async function createBoard(formData: FormData) {
  const name = String(formData.get("name") || "").trim();
  const type = String(formData.get("type") || "feedback");
  console.log("createBoard: name=", name, "type=", type);
  
  if (!name) {
    console.log("createBoard: no name provided");
    return;
  }

  const supabase = await createClient();
  const { data: userRes } = await supabase.auth.getUser();
  console.log("createBoard: user=", userRes?.user?.id);
  
  if (!userRes?.user) {
    console.log("createBoard: no user found");
    return;
  }

  // Find one organization for the current user (using RPC to bypass RLS)
  const { data: orgId, error: membershipError } = await supabase
    .rpc('get_user_org', { user_id: userRes.user.id });

  console.log("createBoard: orgId=", orgId, "error=", membershipError);

  if (!orgId) {
    console.log("createBoard: no organization found");
    return;
  }

  const { error } = await supabase.from("boards").insert({
    organization_id: orgId,
    name,
    type,
    is_public: true,
  });
  
  console.log("createBoard: insert error=", error);
  
  if (error) {
    console.log("createBoard: insert failed:", error.message);
    return;
  }
  
  console.log("createBoard: success, revalidating");
  revalidatePath("/boards");
  return;
}

export async function renameBoard(formData: FormData) {
  const id = String(formData.get("id") || "");
  const name = String(formData.get("name") || "").trim();
  if (!id || !name) return;

  const supabase = await createClient();
  const { error } = await supabase.from("boards").update({ name }).eq("id", id);
  if (error) return;
  revalidatePath("/boards");
  return;
}

export async function deleteBoard(formData: FormData) {
  const id = String(formData.get("id") || "");
  if (!id) return;

  const supabase = await createClient();
  // Soft delete by setting deleted_at so views exclude it
  const { error } = await supabase.from("boards").update({ deleted_at: new Date().toISOString() }).eq("id", id);
  if (error) return;
  revalidatePath("/boards");
  return;
}


