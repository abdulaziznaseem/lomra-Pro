import Link from "next/link";

import { routes } from "@/lib/routes";

export function TopBar() {
  return (
    <header className="sticky top-0 z-30 border-b border-cream-300 bg-cream-100/90 backdrop-blur">
      <div className="mx-auto flex h-14 max-w-lg items-center justify-between px-4">
        <Link
          href={routes.discover}
          className="font-display text-2xl font-semibold tracking-tight text-terracotta-600"
        >
          Lomra
        </Link>
        <span className="text-xs text-ink-400">Accra</span>
      </div>
    </header>
  );
}
