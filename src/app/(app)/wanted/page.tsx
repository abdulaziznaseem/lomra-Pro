import type { Metadata } from "next";

import { PageShell, RouteStub } from "@/components/app-shell/page-shell";

export const metadata: Metadata = { title: "Wanted" };

export default function WantedPage() {
  return (
    <PageShell
      title="Wanted"
      subtitle="Books readers nearby are looking for."
    >
      <RouteStub note="Wanted posts feed and composer go here, backed by wanted_posts." />
    </PageShell>
  );
}
