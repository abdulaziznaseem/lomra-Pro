import type { Metadata } from "next";

import { PageShell, RouteStub } from "@/components/app-shell/page-shell";

export const metadata: Metadata = { title: "Book" };

export default async function BookPage({
  params,
}: {
  params: Promise<{ id: string }>;
}) {
  const { id } = await params;

  return (
    <PageShell title="Book" subtitle={`books.id ${id}`}>
      <RouteStub note="Shared book record. Copies for sale, reviews, who has it on a shelf, and the follow button all hang off this one books row." />
    </PageShell>
  );
}
