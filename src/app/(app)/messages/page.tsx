import type { Metadata } from "next";

import { PageShell, RouteStub } from "@/components/app-shell/page-shell";

export const metadata: Metadata = { title: "Messages" };

export default function MessagesPage() {
  return (
    <PageShell title="Messages" subtitle="Arrange a meet-up with the seller.">
      <RouteStub note="Conversation list goes here. conversations and messages are on the realtime publication and are readable only by the two participants." />
    </PageShell>
  );
}
