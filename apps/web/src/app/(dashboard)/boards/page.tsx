import { redirect } from "next/navigation";
import { createClient } from "@/lib/supabase/server";
import Link from "next/link";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { Input } from "@/components/ui/input";
import { Button } from "@/components/ui/button";
import { createBoard, renameBoard, deleteBoard } from "./actions";

type Board = { id: string; name: string; type: string; is_public: boolean };

export default async function BoardsPage() {
  const supabase = await createClient();
  const { data: userData, error } = await supabase.auth.getUser();
  if (error || !userData?.user) redirect("/auth/login");

  const { data: boards, error: boardsError } = await supabase
    .from("v_boards")
    .select("id,name,type,is_public")
    .limit(20);

  if (boardsError) {
    return <div className="text-sm text-red-600">Failed to load boards.</div>;
  }

  return (
    <div className="grid gap-6">
      <form action={createBoard} className="flex items-center gap-2">
        <Input name="name" placeholder="New board name" className="max-w-xs" />
        <input type="hidden" name="type" value="feedback" />
        <Button type="submit">Create</Button>
      </form>
      <div className="grid gap-3">
        {(boards as Board[] | null)?.map((b) => (
          <Card key={b.id}>
            <CardHeader>
              <CardTitle className="text-base">{b.name}</CardTitle>
            </CardHeader>
            <CardContent className="flex items-center justify-between">
              <div className="text-xs text-muted-foreground">{b.type} · {b.is_public ? "Public" : "Private"}</div>
              <div className="flex items-center gap-2">
                <form action={renameBoard} className="flex items-center gap-2">
                  <input type="hidden" name="id" value={b.id} />
                  <Input name="name" placeholder="Rename" className="h-8 w-36" />
                  <Button type="submit" variant="outline" className="h-8 px-3 text-xs">Rename</Button>
                </form>
                <form action={deleteBoard}>
                  <input type="hidden" name="id" value={b.id} />
                  <Button type="submit" variant="destructive" className="h-8 px-3 text-xs">Delete</Button>
                </form>
                <Link href={`/boards/${b.id}`} className="text-xs underline">Open</Link>
              </div>
            </CardContent>
          </Card>
        ))}
      </div>
    </div>
  );
}


