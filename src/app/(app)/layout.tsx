import { BottomNav } from "@/components/app-shell/bottom-nav";
import { TopBar } from "@/components/app-shell/top-bar";

export default function AppLayout({
  children,
}: Readonly<{ children: React.ReactNode }>) {
  return (
    <div className="min-h-dvh">
      <TopBar />
      <main className="mx-auto max-w-lg">{children}</main>
      <BottomNav />
    </div>
  );
}
