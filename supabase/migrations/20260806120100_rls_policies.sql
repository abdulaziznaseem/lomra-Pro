-- Lomra — row level security
--
-- Shape of the rules:
--   * Public read for the discovery surface: profiles, books, shelves, active
--     listings and active wanted posts.
--   * Write only your own rows, always keyed on auth.uid().
--   * Conversations and messages are visible and writable only to the two
--     participants, and a block in either direction stops new messages.
--
-- auth.uid() is wrapped in `(select auth.uid())` throughout so Postgres treats
-- it as an initplan (evaluated once) rather than per row.

set search_path = public, extensions;

-- ---------------------------------------------------------------------------
-- Security-definer helpers
--
-- These bypass RLS on purpose. A policy on `messages` has to see block rows it
-- does not own, and reading `conversations` from a policy on `messages` would
-- otherwise recurse. Both are read-only and take explicit arguments.
-- ---------------------------------------------------------------------------

create or replace function public.is_blocked(a uuid, b uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.blocks bl
    where (bl.blocker_id = a and bl.blocked_id = b)
       or (bl.blocker_id = b and bl.blocked_id = a)
  );
$$;

create or replace function public.is_conversation_participant(
  in_conversation_id uuid,
  in_user_id uuid
)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.conversations c
    where c.id = in_conversation_id
      and (c.buyer_id = in_user_id or c.seller_id = in_user_id)
  );
$$;

create or replace function public.owns_shelf_item(in_shelf_item_id uuid, in_user_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.shelf_items si
    where si.id = in_shelf_item_id
      and si.user_id = in_user_id
  );
$$;

create or replace function public.owns_listing(in_listing_id uuid, in_user_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.listings l
    where l.id = in_listing_id
      and l.seller_id = in_user_id
  );
$$;

create or replace function public.listing_is_visible(in_listing_id uuid, in_user_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.listings l
    where l.id = in_listing_id
      and (l.status = 'active' or l.seller_id = in_user_id)
  );
$$;

revoke execute on function public.is_blocked(uuid, uuid) from public;
revoke execute on function public.is_conversation_participant(uuid, uuid) from public;
revoke execute on function public.owns_shelf_item(uuid, uuid) from public;
revoke execute on function public.owns_listing(uuid, uuid) from public;
revoke execute on function public.listing_is_visible(uuid, uuid) from public;

grant execute on function public.is_blocked(uuid, uuid) to authenticated;
grant execute on function public.is_conversation_participant(uuid, uuid) to authenticated;
grant execute on function public.owns_shelf_item(uuid, uuid) to authenticated;
grant execute on function public.owns_listing(uuid, uuid) to authenticated;
grant execute on function public.listing_is_visible(uuid, uuid) to anon, authenticated;

-- ---------------------------------------------------------------------------
-- Enable RLS everywhere
-- ---------------------------------------------------------------------------

alter table public.profiles          enable row level security;
alter table public.books             enable row level security;
alter table public.shelf_items       enable row level security;
alter table public.listings          enable row level security;
alter table public.listing_photos    enable row level security;
alter table public.wanted_posts      enable row level security;
alter table public.follows           enable row level security;
alter table public.conversations     enable row level security;
alter table public.messages          enable row level security;
alter table public.reviews           enable row level security;
alter table public.reports           enable row level security;
alter table public.blocks            enable row level security;
alter table public.discovery_events  enable row level security;

-- ---------------------------------------------------------------------------
-- profiles
-- ---------------------------------------------------------------------------

create policy "Profiles are publicly readable"
  on public.profiles for select
  to anon, authenticated
  using (true);

create policy "Users insert their own profile"
  on public.profiles for insert
  to authenticated
  with check (id = (select auth.uid()));

create policy "Users update their own profile"
  on public.profiles for update
  to authenticated
  using (id = (select auth.uid()))
  with check (id = (select auth.uid()));

-- No delete policy: profiles die with the auth.users row.

-- ---------------------------------------------------------------------------
-- books — shared records, so reads are open and edits are conservative
-- ---------------------------------------------------------------------------

create policy "Books are publicly readable"
  on public.books for select
  to anon, authenticated
  using (true);

create policy "Signed-in users add books"
  on public.books for insert
  to authenticated
  with check (created_by = (select auth.uid()));

-- Only the creator may correct a book they typed in by hand. Records imported
-- from Open Library are treated as canonical and are not editable from the app.
create policy "Creators update their own user-created books"
  on public.books for update
  to authenticated
  using (created_by = (select auth.uid()) and source = 'user_created')
  with check (created_by = (select auth.uid()) and source = 'user_created');

-- No delete policy: books are shared and may be referenced by other users.

-- ---------------------------------------------------------------------------
-- shelf_items — shelves are public
-- ---------------------------------------------------------------------------

create policy "Shelves are publicly readable"
  on public.shelf_items for select
  to anon, authenticated
  using (true);

create policy "Users insert their own shelf items"
  on public.shelf_items for insert
  to authenticated
  with check (user_id = (select auth.uid()));

create policy "Users update their own shelf items"
  on public.shelf_items for update
  to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

create policy "Users delete their own shelf items"
  on public.shelf_items for delete
  to authenticated
  using (user_id = (select auth.uid()));

-- ---------------------------------------------------------------------------
-- listings — active listings are public; sellers always see their own
-- ---------------------------------------------------------------------------

create policy "Active listings are publicly readable"
  on public.listings for select
  to anon, authenticated
  using (status = 'active' or seller_id = (select auth.uid()));

create policy "Users list books from their own shelf"
  on public.listings for insert
  to authenticated
  with check (
    seller_id = (select auth.uid())
    and public.owns_shelf_item(shelf_item_id, (select auth.uid()))
  );

create policy "Sellers update their own listings"
  on public.listings for update
  to authenticated
  using (seller_id = (select auth.uid()))
  with check (seller_id = (select auth.uid()));

create policy "Sellers delete their own listings"
  on public.listings for delete
  to authenticated
  using (seller_id = (select auth.uid()));

-- ---------------------------------------------------------------------------
-- listing_photos — visibility follows the parent listing
-- ---------------------------------------------------------------------------

create policy "Listing photos follow listing visibility"
  on public.listing_photos for select
  to anon, authenticated
  using (public.listing_is_visible(listing_id, (select auth.uid())));

create policy "Sellers add photos to their own listings"
  on public.listing_photos for insert
  to authenticated
  with check (public.owns_listing(listing_id, (select auth.uid())));

create policy "Sellers update photos on their own listings"
  on public.listing_photos for update
  to authenticated
  using (public.owns_listing(listing_id, (select auth.uid())))
  with check (public.owns_listing(listing_id, (select auth.uid())));

create policy "Sellers delete photos from their own listings"
  on public.listing_photos for delete
  to authenticated
  using (public.owns_listing(listing_id, (select auth.uid())));

-- ---------------------------------------------------------------------------
-- wanted_posts
-- ---------------------------------------------------------------------------

create policy "Active wanted posts are publicly readable"
  on public.wanted_posts for select
  to anon, authenticated
  using (status = 'active' or user_id = (select auth.uid()));

create policy "Users insert their own wanted posts"
  on public.wanted_posts for insert
  to authenticated
  with check (user_id = (select auth.uid()));

create policy "Users update their own wanted posts"
  on public.wanted_posts for update
  to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

create policy "Users delete their own wanted posts"
  on public.wanted_posts for delete
  to authenticated
  using (user_id = (select auth.uid()));

-- ---------------------------------------------------------------------------
-- follows — public counts, private writes
-- ---------------------------------------------------------------------------

create policy "Follows are publicly readable"
  on public.follows for select
  to anon, authenticated
  using (true);

create policy "Users create their own follows"
  on public.follows for insert
  to authenticated
  with check (
    follower_id = (select auth.uid())
    and (
      target_type <> 'user'
      or not public.is_blocked((select auth.uid()), target_id)
    )
  );

create policy "Users delete their own follows"
  on public.follows for delete
  to authenticated
  using (follower_id = (select auth.uid()));

-- ---------------------------------------------------------------------------
-- conversations — the two participants only
-- ---------------------------------------------------------------------------

create policy "Participants read their conversations"
  on public.conversations for select
  to authenticated
  using (
    buyer_id = (select auth.uid())
    or seller_id = (select auth.uid())
  );

-- Only a buyer opens a thread, only against a live listing they do not own, and
-- never across a block.
create policy "Buyers open conversations on active listings"
  on public.conversations for insert
  to authenticated
  with check (
    buyer_id = (select auth.uid())
    and seller_id <> (select auth.uid())
    and not public.is_blocked((select auth.uid()), seller_id)
    and exists (
      select 1
      from public.listings l
      where l.id = listing_id
        and l.status = 'active'
        and l.seller_id = conversations.seller_id
    )
  );

create policy "Participants update their conversations"
  on public.conversations for update
  to authenticated
  using (
    buyer_id = (select auth.uid())
    or seller_id = (select auth.uid())
  )
  with check (
    buyer_id = (select auth.uid())
    or seller_id = (select auth.uid())
  );

-- No delete policy: threads are archived via `state`, never removed.

-- ---------------------------------------------------------------------------
-- messages — the two participants only; blocks stop new messages
-- ---------------------------------------------------------------------------

create policy "Participants read messages in their conversations"
  on public.messages for select
  to authenticated
  using (public.is_conversation_participant(conversation_id, (select auth.uid())));

create policy "Participants send messages unless blocked"
  on public.messages for insert
  to authenticated
  with check (
    sender_id = (select auth.uid())
    and exists (
      select 1
      from public.conversations c
      where c.id = conversation_id
        and c.state = 'active'
        and (c.buyer_id = (select auth.uid()) or c.seller_id = (select auth.uid()))
        and not public.is_blocked(c.buyer_id, c.seller_id)
    )
  );

-- The recipient marks a message read; senders cannot edit what they sent.
create policy "Recipients mark messages read"
  on public.messages for update
  to authenticated
  using (
    sender_id <> (select auth.uid())
    and public.is_conversation_participant(conversation_id, (select auth.uid()))
  )
  with check (
    sender_id <> (select auth.uid())
    and public.is_conversation_participant(conversation_id, (select auth.uid()))
  );

-- No delete policy: message history is immutable.

-- ---------------------------------------------------------------------------
-- reviews
-- ---------------------------------------------------------------------------

create policy "Reviews are publicly readable"
  on public.reviews for select
  to anon, authenticated
  using (true);

create policy "Users write their own reviews"
  on public.reviews for insert
  to authenticated
  with check (
    user_id = (select auth.uid())
    and (
      subject_type <> 'seller'
      or not public.is_blocked((select auth.uid()), subject_id)
    )
  );

create policy "Users update their own reviews"
  on public.reviews for update
  to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

create policy "Users delete their own reviews"
  on public.reviews for delete
  to authenticated
  using (user_id = (select auth.uid()));

-- ---------------------------------------------------------------------------
-- reports — write-only from the client; triage happens with the service role
-- ---------------------------------------------------------------------------

create policy "Users read their own reports"
  on public.reports for select
  to authenticated
  using (reporter_id = (select auth.uid()));

create policy "Users file their own reports"
  on public.reports for insert
  to authenticated
  with check (reporter_id = (select auth.uid()));

-- No update or delete policy: reports are immutable once filed.

-- ---------------------------------------------------------------------------
-- blocks — private to the blocker
-- ---------------------------------------------------------------------------

create policy "Users read their own blocks"
  on public.blocks for select
  to authenticated
  using (blocker_id = (select auth.uid()));

create policy "Users create their own blocks"
  on public.blocks for insert
  to authenticated
  with check (blocker_id = (select auth.uid()));

create policy "Users delete their own blocks"
  on public.blocks for delete
  to authenticated
  using (blocker_id = (select auth.uid()));

-- ---------------------------------------------------------------------------
-- discovery_events — append-only instrumentation
-- ---------------------------------------------------------------------------

create policy "Users read their own discovery events"
  on public.discovery_events for select
  to authenticated
  using (user_id = (select auth.uid()));

create policy "Users log their own discovery events"
  on public.discovery_events for insert
  to authenticated
  with check (user_id = (select auth.uid()));

-- No update or delete policy: the event log is append-only.
