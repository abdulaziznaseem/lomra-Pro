import type { Metadata } from "next";

import { PageShell, RouteStub } from "@/components/app-shell/page-shell";

export const metadata: Metadata = { title: "Discover" };

export default function DiscoverPage() {
  return (
    <PageShell
      title="Discover"
      subtitle="Books for sale near you, in km from where you are."
    >
      <RouteStub note="Proximity feed goes here. The data layer is ready: listings_near(lat, lng, radius_km) returns active listings ordered by distance, and discovery_events logs impressions and taps per bucket." />
    </PageShell>
  );
}
