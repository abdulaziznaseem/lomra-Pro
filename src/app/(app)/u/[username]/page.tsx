import type { Metadata } from "next";

import { PageShell, RouteStub } from "@/components/app-shell/page-shell";

export const metadata: Metadata = { title: "Profile" };

export default async function ProfilePage({
  params,
}: {
  params: Promise<{ username: string }>;
}) {
  const { username } = await params;

  return (
    <PageShell title={`@${username}`} subtitle="Shelf, listings and reviews.">
      <RouteStub note="Public profile. Usernames are case-insensitively unique, so look the profile up on lower(username)." />
    </PageShell>
  );
}
