/** Shared page frame: a display-font title, optional subtitle, then content. */
export function PageShell({
  title,
  subtitle,
  children,
}: {
  title: string;
  subtitle?: string;
  children?: React.ReactNode;
}) {
  return (
    <section className="px-4 py-6">
      <h1 className="font-display text-3xl text-ink-900">{title}</h1>
      {subtitle ? (
        <p className="mt-1 text-sm text-ink-500">{subtitle}</p>
      ) : null}
      <div className="mt-6">{children}</div>
    </section>
  );
}

/** Marks a route that exists but has no feature work yet. */
export function RouteStub({ note }: { note: string }) {
  return (
    <div className="rounded-card border border-dashed border-cream-400 bg-cream-50 p-6 text-sm text-ink-500">
      {note}
    </div>
  );
}
