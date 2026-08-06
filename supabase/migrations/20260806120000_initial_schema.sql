-- Lomra — initial schema
-- Book marketplace for readers in Accra, Ghana.
-- Cash-in-person sales; no payments in app. Currency GHS, distances in km.

set search_path = public, extensions;

create extension if not exists postgis with schema extensions;

-- ---------------------------------------------------------------------------
-- Enums
-- ---------------------------------------------------------------------------

create type book_source as enum ('open_library', 'user_created');

create type shelf_item_status as enum ('owned', 'for_sale');

-- 'lend' is groundwork for a future release; only 'sale' is used today.
create type listing_type as enum ('sale', 'lend');

create type listing_status as enum ('active', 'sold', 'withdrawn');

create type listing_condition as enum (
  'new',
  'like_new',
  'very_good',
  'good',
  'acceptable'
);

create type wanted_post_status as enum ('active', 'fulfilled', 'withdrawn');

create type follow_target_type as enum ('user', 'book');

create type conversation_state as enum ('active', 'archived', 'closed');

create type review_subject_type as enum ('book', 'seller');

create type report_subject_type as enum (
  'user',
  'listing',
  'book',
  'message',
  'wanted_post',
  'review'
);

create type report_reason as enum (
  'spam',
  'scam',
  'inappropriate',
  'counterfeit',
  'harassment',
  'wrong_book',
  'other'
);

create type discovery_bucket as enum ('personalised', 'popular', 'wildcard');

create type discovery_action as enum ('impression', 'tap');

-- ---------------------------------------------------------------------------
-- Shared trigger helpers
-- ---------------------------------------------------------------------------

create or replace function public.set_updated_at()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

-- ---------------------------------------------------------------------------
-- profiles
-- ---------------------------------------------------------------------------

create table public.profiles (
  id            uuid primary key references auth.users (id) on delete cascade,
  username      text not null,
  display_name  text,
  bio           text,
  avatar_url    text,
  neighbourhood text,
  location      geography(Point, 4326),
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),

  constraint profiles_username_format
    check (username ~ '^[a-zA-Z0-9_]{3,30}$'),
  constraint profiles_bio_length check (char_length(bio) <= 500),
  constraint profiles_display_name_length check (char_length(display_name) <= 80)
);

-- Usernames are case-insensitively unique; the stored casing is preserved.
create unique index profiles_username_lower_key
  on public.profiles (lower(username));

create index profiles_location_gix
  on public.profiles using gist (location);

create index profiles_neighbourhood_idx
  on public.profiles (neighbourhood)
  where neighbourhood is not null;

create trigger profiles_set_updated_at
  before update on public.profiles
  for each row execute function public.set_updated_at();

-- ---------------------------------------------------------------------------
-- books  (shared records: listings, reviews, shelves and follows all point here)
-- ---------------------------------------------------------------------------

create table public.books (
  id              uuid primary key default gen_random_uuid(),
  title           text not null,
  author          text,
  cover_url       text,
  publisher       text,
  published_year  smallint,
  isbn            text,
  open_library_id text,
  source          book_source not null default 'user_created',
  created_by      uuid references auth.users (id) on delete set null,
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now(),

  constraint books_title_not_blank check (char_length(btrim(title)) > 0),
  constraint books_published_year_range
    check (published_year is null
           or published_year between 1000 and (extract(year from now())::int + 1)),
  -- Digits only, 10 or 13 (X check digit allowed on ISBN-10). Normalise on write.
  constraint books_isbn_format check (isbn is null or isbn ~ '^(\d{9}[\dXx]|\d{13})$')
);

-- Dedupe keys for the shared-book model.
create unique index books_isbn_key
  on public.books (isbn) where isbn is not null;

create unique index books_open_library_id_key
  on public.books (open_library_id) where open_library_id is not null;

create index books_created_by_idx on public.books (created_by);

-- Title/author search.
create index books_search_idx
  on public.books
  using gin (to_tsvector('simple', coalesce(title, '') || ' ' || coalesce(author, '')));

create trigger books_set_updated_at
  before update on public.books
  for each row execute function public.set_updated_at();

-- ---------------------------------------------------------------------------
-- shelf_items
-- ---------------------------------------------------------------------------

create table public.shelf_items (
  id         uuid primary key default gen_random_uuid(),
  user_id    uuid not null references auth.users (id) on delete cascade,
  book_id    uuid not null references public.books (id) on delete cascade,
  status     shelf_item_status not null default 'owned',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),

  -- One row per book per shelf; `status` flips when the copy goes up for sale.
  constraint shelf_items_user_book_key unique (user_id, book_id)
);

create index shelf_items_user_id_idx on public.shelf_items (user_id, status);
create index shelf_items_book_id_idx on public.shelf_items (book_id);

create trigger shelf_items_set_updated_at
  before update on public.shelf_items
  for each row execute function public.set_updated_at();

-- ---------------------------------------------------------------------------
-- listings
-- ---------------------------------------------------------------------------

create table public.listings (
  id               uuid primary key default gen_random_uuid(),
  shelf_item_id    uuid not null references public.shelf_items (id) on delete cascade,
  seller_id        uuid not null references auth.users (id) on delete cascade,
  book_id          uuid not null references public.books (id) on delete cascade,
  type             listing_type not null default 'sale',
  price            numeric(10, 2),
  currency         char(3) not null default 'GHS',
  condition        listing_condition,
  description      text,
  status           listing_status not null default 'active',
  -- Logged flag only; no UI behaviour in this release.
  lending_interest boolean not null default false,
  location         geography(Point, 4326),
  created_at       timestamptz not null default now(),
  updated_at       timestamptz not null default now(),

  constraint listings_currency_supported check (currency = 'GHS'),
  constraint listings_price_positive check (price is null or price >= 0),
  -- Sales must be priced; lends must not be.
  constraint listings_price_matches_type check (
    (type = 'sale' and price is not null) or
    (type = 'lend' and price is null)
  ),
  constraint listings_description_length check (char_length(description) <= 2000)
);

-- A shelf item can only be on the market once at a time.
create unique index listings_one_active_per_shelf_item
  on public.listings (shelf_item_id)
  where status = 'active';

create index listings_location_gix
  on public.listings using gist (location);

-- Proximity browse: filter to active rows first, then sort by distance.
create index listings_active_location_gix
  on public.listings using gist (location)
  where status = 'active';

create index listings_seller_id_idx on public.listings (seller_id, status);
create index listings_book_id_idx on public.listings (book_id, status);
create index listings_status_created_at_idx on public.listings (status, created_at desc);

create trigger listings_set_updated_at
  before update on public.listings
  for each row execute function public.set_updated_at();

-- Keep the denormalised seller/book columns honest against the shelf item.
create or replace function public.listings_sync_from_shelf_item()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user_id uuid;
  v_book_id uuid;
begin
  select si.user_id, si.book_id into v_user_id, v_book_id
  from public.shelf_items si
  where si.id = new.shelf_item_id;

  if v_user_id is null then
    raise exception 'shelf_item % does not exist', new.shelf_item_id;
  end if;

  new.seller_id := v_user_id;
  new.book_id := v_book_id;
  return new;
end;
$$;

create trigger listings_sync_from_shelf_item
  before insert or update of shelf_item_id on public.listings
  for each row execute function public.listings_sync_from_shelf_item();

-- ---------------------------------------------------------------------------
-- listing_photos
-- ---------------------------------------------------------------------------

create table public.listing_photos (
  id         uuid primary key default gen_random_uuid(),
  listing_id uuid not null references public.listings (id) on delete cascade,
  url        text not null,
  position   smallint not null default 0,

  constraint listing_photos_position_range check (position between 0 and 9),
  constraint listing_photos_listing_position_key unique (listing_id, position)
    deferrable initially deferred
);

create index listing_photos_listing_id_idx
  on public.listing_photos (listing_id, position);

-- ---------------------------------------------------------------------------
-- wanted_posts
-- ---------------------------------------------------------------------------

create table public.wanted_posts (
  id         uuid primary key default gen_random_uuid(),
  user_id    uuid not null references auth.users (id) on delete cascade,
  book_id    uuid not null references public.books (id) on delete cascade,
  note       text,
  status     wanted_post_status not null default 'active',
  location   geography(Point, 4326),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),

  constraint wanted_posts_note_length check (char_length(note) <= 1000)
);

create unique index wanted_posts_one_active_per_book
  on public.wanted_posts (user_id, book_id)
  where status = 'active';

create index wanted_posts_location_gix
  on public.wanted_posts using gist (location);

create index wanted_posts_user_id_idx on public.wanted_posts (user_id, status);
create index wanted_posts_book_id_idx on public.wanted_posts (book_id, status);
create index wanted_posts_status_created_at_idx
  on public.wanted_posts (status, created_at desc);

create trigger wanted_posts_set_updated_at
  before update on public.wanted_posts
  for each row execute function public.set_updated_at();

-- ---------------------------------------------------------------------------
-- follows  (polymorphic: a user or a book)
-- ---------------------------------------------------------------------------

create table public.follows (
  id          uuid primary key default gen_random_uuid(),
  follower_id uuid not null references auth.users (id) on delete cascade,
  target_type follow_target_type not null,
  target_id   uuid not null,
  created_at  timestamptz not null default now(),

  constraint follows_unique_target unique (follower_id, target_type, target_id),
  constraint follows_no_self_follow
    check (target_type <> 'user' or target_id <> follower_id)
);

create index follows_follower_idx on public.follows (follower_id, target_type);
create index follows_target_idx on public.follows (target_type, target_id);

-- ---------------------------------------------------------------------------
-- blocks  (declared before conversations/messages: their policies depend on it)
-- ---------------------------------------------------------------------------

create table public.blocks (
  id         uuid primary key default gen_random_uuid(),
  blocker_id uuid not null references auth.users (id) on delete cascade,
  blocked_id uuid not null references auth.users (id) on delete cascade,
  created_at timestamptz not null default now(),

  constraint blocks_unique_pair unique (blocker_id, blocked_id),
  constraint blocks_no_self_block check (blocker_id <> blocked_id)
);

create index blocks_blocker_idx on public.blocks (blocker_id);
create index blocks_blocked_idx on public.blocks (blocked_id);

-- ---------------------------------------------------------------------------
-- conversations / messages
-- ---------------------------------------------------------------------------

create table public.conversations (
  id              uuid primary key default gen_random_uuid(),
  listing_id      uuid not null references public.listings (id) on delete cascade,
  buyer_id        uuid not null references auth.users (id) on delete cascade,
  seller_id       uuid not null references auth.users (id) on delete cascade,
  state           conversation_state not null default 'active',
  last_message_at timestamptz,
  created_at      timestamptz not null default now(),

  constraint conversations_distinct_participants check (buyer_id <> seller_id),
  -- One thread per buyer per listing.
  constraint conversations_listing_buyer_key unique (listing_id, buyer_id)
);

create index conversations_buyer_idx
  on public.conversations (buyer_id, last_message_at desc nulls last);
create index conversations_seller_idx
  on public.conversations (seller_id, last_message_at desc nulls last);
create index conversations_listing_idx on public.conversations (listing_id);

create table public.messages (
  id              uuid primary key default gen_random_uuid(),
  conversation_id uuid not null references public.conversations (id) on delete cascade,
  sender_id       uuid not null references auth.users (id) on delete cascade,
  body            text not null,
  created_at      timestamptz not null default now(),
  read_at         timestamptz,

  constraint messages_body_not_blank check (char_length(btrim(body)) > 0),
  constraint messages_body_length check (char_length(body) <= 4000)
);

create index messages_conversation_idx
  on public.messages (conversation_id, created_at desc);
create index messages_sender_idx on public.messages (sender_id);
create index messages_unread_idx
  on public.messages (conversation_id)
  where read_at is null;

-- Advance the conversation's last_message_at as messages land.
create or replace function public.messages_touch_conversation()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  update public.conversations
  set last_message_at = new.created_at
  where id = new.conversation_id
    and (last_message_at is null or last_message_at < new.created_at);
  return new;
end;
$$;

create trigger messages_touch_conversation
  after insert on public.messages
  for each row execute function public.messages_touch_conversation();

-- ---------------------------------------------------------------------------
-- reviews  (polymorphic: a book or a seller)
-- ---------------------------------------------------------------------------

create table public.reviews (
  id           uuid primary key default gen_random_uuid(),
  user_id      uuid not null references auth.users (id) on delete cascade,
  subject_type review_subject_type not null,
  subject_id   uuid not null,
  rating       smallint not null,
  body         text,
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now(),

  constraint reviews_rating_range check (rating between 1 and 5),
  constraint reviews_body_length check (char_length(body) <= 2000),
  constraint reviews_one_per_subject unique (user_id, subject_type, subject_id),
  constraint reviews_no_self_review
    check (subject_type <> 'seller' or subject_id <> user_id)
);

create index reviews_subject_idx on public.reviews (subject_type, subject_id);
create index reviews_user_idx on public.reviews (user_id);

create trigger reviews_set_updated_at
  before update on public.reviews
  for each row execute function public.set_updated_at();

-- ---------------------------------------------------------------------------
-- reports
-- ---------------------------------------------------------------------------

create table public.reports (
  id           uuid primary key default gen_random_uuid(),
  reporter_id  uuid not null references auth.users (id) on delete cascade,
  subject_type report_subject_type not null,
  subject_id   uuid not null,
  reason       report_reason not null,
  note         text,
  created_at   timestamptz not null default now(),

  constraint reports_note_length check (char_length(note) <= 2000)
);

create index reports_subject_idx on public.reports (subject_type, subject_id);
create index reports_reporter_idx on public.reports (reporter_id);

-- ---------------------------------------------------------------------------
-- discovery_events  (feed instrumentation)
-- ---------------------------------------------------------------------------

create table public.discovery_events (
  id         uuid primary key default gen_random_uuid(),
  user_id    uuid not null references auth.users (id) on delete cascade,
  listing_id uuid not null references public.listings (id) on delete cascade,
  bucket     discovery_bucket not null,
  action     discovery_action not null,
  created_at timestamptz not null default now()
);

create index discovery_events_user_idx
  on public.discovery_events (user_id, created_at desc);
create index discovery_events_listing_idx
  on public.discovery_events (listing_id, bucket, action);
create index discovery_events_created_at_idx
  on public.discovery_events (created_at desc);

-- ---------------------------------------------------------------------------
-- Auth wiring: every signup gets a profile row
-- ---------------------------------------------------------------------------

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_base text;
  v_username text;
  v_suffix int := 0;
begin
  v_base := coalesce(
    nullif(regexp_replace(new.raw_user_meta_data ->> 'username', '[^a-zA-Z0-9_]', '', 'g'), ''),
    nullif(regexp_replace(split_part(new.email, '@', 1), '[^a-zA-Z0-9_]', '', 'g'), ''),
    'reader'
  );
  v_base := left(v_base, 24);
  if char_length(v_base) < 3 then
    v_base := v_base || 'reader';
  end if;

  v_username := v_base;
  while exists (
    select 1 from public.profiles p where lower(p.username) = lower(v_username)
  ) loop
    v_suffix := v_suffix + 1;
    v_username := left(v_base, 24) || v_suffix::text;
  end loop;

  insert into public.profiles (id, username, display_name)
  values (
    new.id,
    v_username,
    nullif(new.raw_user_meta_data ->> 'display_name', '')
  )
  on conflict (id) do nothing;

  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- ---------------------------------------------------------------------------
-- Proximity helper — distances in km
-- ---------------------------------------------------------------------------

create or replace function public.listings_near(
  in_lat        double precision,
  in_lng        double precision,
  in_radius_km  double precision default 10,
  in_limit      int default 50,
  in_offset     int default 0
)
returns table (
  listing_id  uuid,
  book_id     uuid,
  seller_id   uuid,
  price       numeric,
  currency    char(3),
  condition   listing_condition,
  created_at  timestamptz,
  distance_km double precision
)
language sql
stable
security invoker
set search_path = public, extensions
as $$
  with origin as (
    -- st_setsrid is explicit: casting a geometry with an unknown SRID to
    -- geography is ambiguous.
    select st_setsrid(st_makepoint(in_lng, in_lat), 4326)::geography as g
  )
  select
    l.id,
    l.book_id,
    l.seller_id,
    l.price,
    l.currency,
    l.condition,
    l.created_at,
    st_distance(l.location, origin.g) / 1000.0
  from public.listings l
  cross join origin
  where l.status = 'active'
    and l.location is not null
    and st_dwithin(l.location, origin.g, in_radius_km * 1000.0)
  order by l.location <-> origin.g
  limit greatest(in_limit, 0)
  offset greatest(in_offset, 0);
$$;

-- ---------------------------------------------------------------------------
-- Realtime
-- ---------------------------------------------------------------------------

alter publication supabase_realtime add table public.messages;
alter publication supabase_realtime add table public.conversations;
