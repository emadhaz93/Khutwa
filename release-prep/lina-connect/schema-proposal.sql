-- REVIEW-ONLY SCHEMA PROPOSAL; do not deploy without a verified project
-- and authorization tests. No existing tables are modified.
begin;

create table public.lina_connect_profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null check (char_length(btrim(display_name)) between 1 and 50),
  username text not null unique check (username ~ '^[a-z0-9_]{3,24}$'),
  -- Public app identifier, NOT a phone number, authentication factor, or secret.
  lina_number bigint not null unique default (floor(random()*900000000000+100000000000)::bigint)
    check (lina_number between 100000000000 and 999999999999),
  native_language text not null check (native_language ~ '^[a-z]{2,3}$'),
  learning_language text not null check (learning_language ~ '^[a-z]{2,3}$'),
  level text not null check (level in ('A1','A2','B1','B2','C1','C2')),
  -- self-attestation, not verified age. Pilot requires additional moderation.
  adult_pilot_opt_in boolean not null check (adult_pilot_opt_in),
  created_at timestamptz not null default now()
);
create table public.lina_connect_blocks (
  blocker uuid not null references public.lina_connect_profiles(user_id) on delete cascade,
  blocked uuid not null references public.lina_connect_profiles(user_id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key(blocker,blocked),
  check(blocker <> blocked)
);
create table public.lina_connect_friends (
  id uuid primary key default gen_random_uuid(),
  requester uuid not null references public.lina_connect_profiles(user_id) on delete cascade,
  recipient uuid not null references public.lina_connect_profiles(user_id) on delete cascade,
  status text not null default 'pending' check(status in ('pending','accepted','declined')),
  created_at timestamptz not null default now(),
  check(requester <> recipient)
);
create unique index lina_connect_friend_pair on public.lina_connect_friends(least(requester,recipient),greatest(requester,recipient));
create index lina_connect_friend_recipient on public.lina_connect_friends(recipient,status);
create index lina_connect_friend_requester on public.lina_connect_friends(requester,status);
create index lina_connect_block_recipient on public.lina_connect_blocks(blocked,blocker);
create table public.lina_connect_messages (
  id uuid primary key default gen_random_uuid(),
  friendship_id uuid not null references public.lina_connect_friends(id) on delete cascade,
  sender uuid not null references public.lina_connect_profiles(user_id) on delete cascade,
  body text not null check (char_length(btrim(body)) between 1 and 2000),
  created_at timestamptz not null default now()
);
create index lina_connect_message_thread on public.lina_connect_messages(friendship_id,created_at,id);
create table public.lina_connect_reports (
  id uuid primary key default gen_random_uuid(),
  reporter uuid not null references auth.users(id) on delete cascade,
  -- A report keeps a snapshot of the reported message, even when the sender removes a friendship.
  message_id uuid not null,
  reported_sender uuid not null,
  message_snapshot text not null check(char_length(message_snapshot) between 1 and 2000),
  reason text not null check(reason in ('harassment','spam','sexual_content','threat','other')),
  created_at timestamptz not null default now(),
  unique(reporter,message_id)
);

alter table public.lina_connect_profiles enable row level security;
alter table public.lina_connect_blocks enable row level security;
alter table public.lina_connect_friends enable row level security;
alter table public.lina_connect_messages enable row level security;
alter table public.lina_connect_reports enable row level security;
revoke all on public.lina_connect_profiles,public.lina_connect_blocks,public.lina_connect_friends,public.lina_connect_messages,public.lina_connect_reports from public,anon,authenticated;
grant select on public.lina_connect_profiles,public.lina_connect_blocks,public.lina_connect_friends,public.lina_connect_messages to authenticated;
grant insert(user_id,display_name,username,native_language,learning_language,level,adult_pilot_opt_in) on public.lina_connect_profiles to authenticated;
grant update(display_name,native_language,learning_language,level) on public.lina_connect_profiles to authenticated;
grant delete on public.lina_connect_profiles to authenticated;
grant insert(blocker,blocked),delete on public.lina_connect_blocks to authenticated;
grant insert(requester,recipient),update(status),delete on public.lina_connect_friends to authenticated;
grant insert(friendship_id,sender,body) on public.lina_connect_messages to authenticated;

-- Blocks are visible to the two involved users, never to unrelated users.
create policy lina_blocks_read on public.lina_connect_blocks for select to authenticated
using ((select auth.uid()) in (blocker,blocked));
create policy lina_blocks_insert on public.lina_connect_blocks for insert to authenticated
with check ((select auth.uid())=blocker);
create policy lina_blocks_delete on public.lina_connect_blocks for delete to authenticated
using ((select auth.uid())=blocker);

create policy lina_friends_read on public.lina_connect_friends for select to authenticated
using ((select auth.uid()) in (requester,recipient));
create policy lina_friends_request on public.lina_connect_friends for insert to authenticated
with check (
  (select auth.uid())=requester and status='pending'
  and not exists(select 1 from public.lina_connect_blocks b where
    (b.blocker=requester and b.blocked=recipient) or (b.blocker=recipient and b.blocked=requester))
);
create policy lina_friends_accept on public.lina_connect_friends for update to authenticated
using ((select auth.uid())=recipient and status='pending')
with check ((select auth.uid())=recipient and status in ('accepted','declined')
  and not exists(select 1 from public.lina_connect_blocks b where
    (b.blocker=requester and b.blocked=recipient) or (b.blocker=recipient and b.blocked=requester)));
create policy lina_friends_remove on public.lina_connect_friends for delete to authenticated
using ((select auth.uid()) in (requester,recipient));

create policy lina_profiles_read on public.lina_connect_profiles for select to authenticated
using ((select auth.uid())=user_id or (
  exists(select 1 from public.lina_connect_friends f where
    f.status in ('pending','accepted') and ((f.requester=(select auth.uid()) and f.recipient=user_id) or
      (f.recipient=(select auth.uid()) and f.requester=user_id)))
  and not exists(select 1 from public.lina_connect_blocks b where
    (b.blocker=(select auth.uid()) and b.blocked=user_id) or (b.blocked=(select auth.uid()) and b.blocker=user_id))
));
create policy lina_profiles_create on public.lina_connect_profiles for insert to authenticated
with check ((select auth.uid())=user_id and adult_pilot_opt_in and coalesce((auth.jwt()->>'is_anonymous')::boolean,false)=false);
create policy lina_profiles_update on public.lina_connect_profiles for update to authenticated
using ((select auth.uid())=user_id) with check ((select auth.uid())=user_id and adult_pilot_opt_in);
create policy lina_profiles_remove on public.lina_connect_profiles for delete to authenticated using ((select auth.uid())=user_id);

create policy lina_messages_read on public.lina_connect_messages for select to authenticated
using (exists(select 1 from public.lina_connect_friends f where f.id=friendship_id and f.status='accepted'
  and (select auth.uid()) in (f.requester,f.recipient)
  and not exists(select 1 from public.lina_connect_blocks b where
    (b.blocker=f.requester and b.blocked=f.recipient) or (b.blocker=f.recipient and b.blocked=f.requester))));
create policy lina_messages_send on public.lina_connect_messages for insert to authenticated
with check (sender=(select auth.uid()) and exists(select 1 from public.lina_connect_friends f where f.id=friendship_id and f.status='accepted'
  and sender in (f.requester,f.recipient)
  and not exists(select 1 from public.lina_connect_blocks b where
    (b.blocker=f.requester and b.blocked=f.recipient) or (b.blocker=f.recipient and b.blocked=f.requester))));

-- Report submission belongs in a verified server endpoint. It must verify the
-- caller, check thread membership, copy sender/body from the actual message,
-- apply abuse limits and never trust a supplied message snapshot. No client
-- read/write grants on reports until that endpoint is implemented.
commit;
