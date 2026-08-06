import type { Metadata } from "next";

import { PageShell, RouteStub } from "@/components/app-shell/page-shell";

export const metadata: Metadata = { title: "Settings" };

export default function SettingsPage() {
  return (
    <PageShell title="Settings" subtitle="Your profile, neighbourhood and account.">
      <RouteStub note="Profile editing, neighbourhood and location, blocks, and sign-out go here." />
    </PageShell>
  );
}
