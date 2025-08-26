import Link from "next/link";
import { LogoutButton } from "@/components/logout-button";

export default function DashboardLayout({ children }: { children: React.ReactNode }) {
  return (
    <div className="min-h-svh grid grid-rows-[56px_1fr]">
      <header className="flex items-center justify-between px-4 border-b">
        <nav className="flex items-center gap-4 text-sm">
          <Link href="/dashboard" className="font-medium">Dashboard</Link>
          <Link href="/boards">Boards</Link>
        </nav>
        <LogoutButton />
      </header>
      <main className="p-4">{children}</main>
    </div>
  );
}


