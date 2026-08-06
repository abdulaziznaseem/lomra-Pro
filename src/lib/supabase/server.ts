import "server-only";

import { cookies } from "next/headers";
import { createServerClient } from "@supabase/ssr";

import { env, supabaseServiceRoleKey } from "@/lib/env";
import type { Database } from "@/types/database.types";

/**
 * Supabase client for server components, route handlers and server actions.
 * Requests run as the signed-in user, so RLS applies.
 */
export async function createClient() {
  const cookieStore = await cookies();

  return createServerClient<Database>(env.supabaseUrl, env.supabaseAnonKey, {
    cookies: {
      getAll() {
        return cookieStore.getAll();
      },
      setAll(cookiesToSet) {
        try {
          for (const { name, value, options } of cookiesToSet) {
            cookieStore.set(name, value, options);
          }
        } catch {
          // Server components cannot set cookies. The middleware refreshes the
          // session on every request, so it is safe to ignore this here.
        }
      },
    },
  });
}

/**
 * Service-role client. Bypasses RLS — use only for trusted server-side work
 * (moderation queues, analytics rollups, backfills) and never on a path that
 * takes its input straight from the user.
 */
export function createAdminClient() {
  return createServerClient<Database>(
    env.supabaseUrl,
    supabaseServiceRoleKey(),
    {
      cookies: {
        getAll() {
          return [];
        },
        setAll() {
          // The admin client is stateless; it never participates in a session.
        },
      },
    },
  );
}
