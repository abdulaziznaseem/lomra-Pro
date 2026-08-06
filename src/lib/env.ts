/**
 * Environment configuration.
 *
 * `NEXT_PUBLIC_*` values are inlined at build time, so they must be referenced
 * as full literal property accesses on `process.env` rather than looked up
 * dynamically.
 */

function required(value: string | undefined, name: string): string {
  if (!value) {
    throw new Error(
      `Missing environment variable ${name}. Copy .env.example to .env.local and fill it in.`,
    );
  }
  return value;
}

export const env = {
  supabaseUrl: required(
    process.env.NEXT_PUBLIC_SUPABASE_URL,
    "NEXT_PUBLIC_SUPABASE_URL",
  ),
  supabaseAnonKey: required(
    process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY,
    "NEXT_PUBLIC_SUPABASE_ANON_KEY",
  ),
  siteUrl: process.env.NEXT_PUBLIC_SITE_URL ?? "http://localhost:3000",
};

/**
 * Server-only. Bypasses RLS entirely — never import this from a client
 * component or expose the value to the browser.
 */
export function supabaseServiceRoleKey(): string {
  return required(
    process.env.SUPABASE_SERVICE_ROLE_KEY,
    "SUPABASE_SERVICE_ROLE_KEY",
  );
}

/** Accra city centre — the fallback origin for proximity browse. */
export const DEFAULT_ORIGIN = { lat: 5.6037, lng: -0.187 } as const;

/** Default proximity radius, in km. */
export const DEFAULT_RADIUS_KM = 10;

export const CURRENCY = "GHS" as const;
