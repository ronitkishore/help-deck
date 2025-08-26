import { redirect } from "next/navigation";
import { createClient } from "@/lib/supabase/server";
import { createPost, deletePost, updatePost } from "./actions";
import { Input } from "@/components/ui/input";
import { Button } from "@/components/ui/button";
import { Textarea } from "@/components/ui/textarea";

export default async function BoardDetail({ params }: { params: { id: string } }) {
  const supabase = await createClient();
  const { data: userData, error } = await supabase.auth.getUser();
  if (error || !userData?.user) redirect("/auth/login");

  const { data: board } = await supabase
    .from("boards")
    .select("id,name,type,is_public")
    .eq("id", params.id)
    .single();

  const { data: posts } = await supabase
    .from("v_posts")
    .select("id,title,status,created_at")
    .eq("board_id", params.id)
    .order("created_at", { ascending: false });

  return (
    <div className="grid gap-6">
      <div>
        <h1 className="text-lg font-semibold">{board?.name ?? "Board"}</h1>
        <p className="text-sm text-muted-foreground">{board?.type} · {board?.is_public ? "Public" : "Private"}</p>
      </div>

      <form action={createPost} className="grid gap-2 max-w-xl">
        <input type="hidden" name="board_id" value={params.id} />
        <Input name="title" placeholder="Post title" />
        <Textarea name="description" placeholder="Describe the issue or idea" />
        <Button type="submit">Create post</Button>
      </form>

      <div className="grid gap-3">
        {(posts ?? []).map((p) => (
          <div key={p.id} className="flex items-center justify-between border rounded p-3">
            <div className="text-sm">
              <div className="font-medium">{p.title}</div>
              <div className="text-xs text-muted-foreground">{p.status}</div>
            </div>
            <div className="flex items-center gap-2">
              <form action={updatePost} className="flex items-center gap-2">
                <input type="hidden" name="id" value={p.id} />
                <Input name="title" placeholder="Rename" className="h-8 w-36" />
                <Input name="status" placeholder="Status" className="h-8 w-28" />
                <Button type="submit" variant="outline" className="h-8 px-3 text-xs">Update</Button>
              </form>
              <form action={deletePost}>
                <input type="hidden" name="id" value={p.id} />
                <input type="hidden" name="board_id" value={params.id} />
                <Button type="submit" variant="destructive" className="h-8 px-3 text-xs">Delete</Button>
              </form>
            </div>
          </div>
        ))}
      </div>
    </div>
  );
}


