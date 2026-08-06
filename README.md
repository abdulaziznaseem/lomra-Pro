# Lomra

A book marketplace for readers in Accra. Readers list physical books they own,
browse what's for sale nearby, message the seller in the app, and meet up to pay
cash. There are no payments in the app and no seller/buyer split — everyone can
both list and buy.

Books are **shared records**: listings, reviews, shelves and follows all attach
to the same `books` row, so a book page aggregates every copy on the market.

## Stack

Next.js 16 (App Router) · React 19 · TypeScript · Tailwind v4 · Supabase
(Postgres, Auth, Storage, Realtime) · PostGIS for proximity · deployed on Vercel.

Currency is GHS. Distances are km.

## Getting started

```bash
cp .env.example .env.local     # fill in from `supabase start` or the dashboard
npm install
npx supabase start             # local Postgres + Auth + Storage (needs Docker)
npm run db:reset               # apply migrations to the local database
npm run dev
```

Without Docker, point `.env.local` at a hosted Supabase project and push the
migrations with `npm run db:push`.

## Scripts

| Script            | Does                                                        |
| ----------------- | ----------------------------------------------------------- |
| `npm run dev`     | Next dev server                                             |
| `npm run build`   | Production build                                            |
| `npm run lint`    | ESLint                                                      |
| `npm run typecheck` | `tsc --noEmit`                                            |
| `npm run db:start` / `db:stop` | Local Supabase stack                           |
| `npm run db:reset` | Drop and re-apply every migration locally                  |
| `npm run db:diff` | Capture Studio changes as a new migration file              |
| `npm run db:push` | Apply migrations to the linked hosted project               |
| `npm run db:types` | Regenerate `src/types/database.types.ts` from the local db |

## Layout

```
supabase/
  config.toml
  migrations/           schema, RLS and storage — the source of truth
src/
  app/
    (app)/              routes that share the app shell
  components/app-shell/ top bar, bottom nav, page frame
  lib/
    supabase/           browser, server and middleware clients
    env.ts              env config, defaults (Accra origin, radius, currency)
    geo.ts              geography <-> LatLng, distance and price formatting
    routes.ts           URL builders
  types/database.types.ts  generated — do not hand-edit
```

## Working on the database

Migrations are the source of truth. Do not change the schema through the
dashboard or an MCP server: write a migration file, apply it, then regenerate
types.

```bash
npm run db:reset      # verify the migrations apply from scratch
npm run db:types      # refresh src/types/database.types.ts
```

Every table has RLS enabled. The shape of the rules:

- **Public read** — profiles, books, shelves, active listings, active wanted
  posts, follows and reviews.
- **Own rows only** for writes, always keyed on `auth.uid()`.
- **Conversations and messages** are readable and writable only by the two
  participants; a block in either direction stops new messages.
- **Reports, blocks and discovery events** are private to the user who created
  them.

## Conventions

- `type` on `listings` has a `lend` value, but only `sale` is used. Lending is
  groundwork for a future release.
- `lending_interest` is a logged flag with no UI behaviour yet.
- Distances are km; prices are GHS, stored as `numeric(10,2)`.
