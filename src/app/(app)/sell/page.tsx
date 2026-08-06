import type { Metadata } from "next";

import { PageShell, RouteStub } from "@/components/app-shell/page-shell";

export const metadata: Metadata = { title: "Sell a book" };

export default function SellPage() {
  return (
    <PageShell
      title="Sell a book"
      subtitle="Find the book, set a price in GHS, meet the buyer in person."
    >
      <RouteStub note="Listing composer goes here: Open Library search creates or reuses a books row, adds a shelf_items row, then a listings row of type 'sale' with photos." />
    </PageShell>
  );
}
