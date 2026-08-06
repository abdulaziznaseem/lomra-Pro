import type { Metadata } from "next";

import { PageShell, RouteStub } from "@/components/app-shell/page-shell";

export const metadata: Metadata = { title: "Listing" };

export default async function ListingPage({
  params,
}: {
  params: Promise<{ id: string }>;
}) {
  const { id } = await params;

  return (
    <PageShell title="Listing" subtitle={`listings.id ${id}`}>
      <RouteStub note="One seller's copy: photos, condition, price in GHS, distance, and the button that opens a conversation. Payment happens in cash at the meet-up, never in the app." />
    </PageShell>
  );
}
