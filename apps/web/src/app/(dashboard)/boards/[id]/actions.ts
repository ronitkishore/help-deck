"use server";

import { revalidatePath } from "next/cache";
import { createClient } from "@/lib/supabase/server";

export async function createPost(formData: FormData) {
  const boardId = String(formData.get("board_id") || "");
  const title = String(formData.get("title") || "").trim();
  const description = String(formData.get("description") || "").trim();
  if (!boardId || !title) return;

  const supabase = await createClient();
  const { data: userRes } = await supabase.auth.getUser();
  if (!userRes?.user) return;

  // Fetch org from board for scoping
  const { data: b } = await supabase.from("boards").select("organization_id").eq("id", boardId).single();
  if (!b) return;

  const { error } = await supabase.from("posts").insert({
    organization_id: b.organization_id,
    board_id: boardId,
    author_member_id: null,
    title,
    description,
    type: 'feedback',
    status: 'open',
  });
  if (error) return;
  revalidatePath(`/boards/${boardId}`);
  return;
}

export async function updatePost(formData: FormData) {
  const postId = String(formData.get("id") || "");
  const title = String(formData.get("title") || "").trim();
  const status = String(formData.get("status") || "");
  if (!postId) return;

  const supabase = await createClient();
  const { error } = await supabase.from("posts").update({ title, status }).eq("id", postId);
  if (error) return;
  return;
}

export async function deletePost(formData: FormData) {
  const postId = String(formData.get("id") || "");
  const boardId = String(formData.get("board_id") || "");
  if (!postId) return;
  const supabase = await createClient();
  const { error } = await supabase.from("posts").update({ deleted_at: new Date().toISOString() }).eq("id", postId);
  if (error) return;
  revalidatePath(`/boards/${boardId}`);
  return;
}


