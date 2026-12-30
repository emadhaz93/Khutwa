-- Social feature staging schema. NOT deployed. Apply only to a verified Khutwa
-- development project after owner approval of privacy/moderation and integration tests.
begin;
create schema if not exists lina_private;
revoke all on schema lina_private from public;
grant usage on schema lina_private to authenticated;
create table public.lina_profiles (
  user_id uuid primary key references auth.users(id) on delete cascade default auth.uid(),
  username text not null unique check (username ~ '^[a-z0-9_]{3,24}$'),
  lina_id bigint not null unique default (100000000000 + floor(random()*900000000000)::bigint),
  created_at timestamptz not null default now()
);
create table public.lina_friends (
  id uuid primary key default gen_random_uuid(),
  requester uuid not null references public.lina_profiles(user_id) on delete cascade default auth.uid(),
  recipient uuid not null references public.lina_profiles(user_id) on delete cascade,
  status text not null default 'pending' check(status in ('pending','accepted','declined')),
  created_at timestamptz not null default now(), check(requester <> recipient)
);
create unique index lina_friend_pair on public.lina_friends(least(requester,recipient),greatest(requester,recipient));
create table public.lina_blocks (
  blocker uuid not null references public.lina_profiles(user_id) on delete cascade default auth.uid(),
  blocked uuid not null references public.lina_profiles(user_id) on delete cascade,
  primary key(blocker,blocked),check(blocker<>blocked)
);
create table public.lina_messages (
  id uuid primary key default gen_random_uuid(),
  sender uuid not null references public.lina_profiles(user_id) on delete cascade default auth.uid(),
  recipient uuid not null references public.lina_profiles(user_id) on delete cascade,
  body text not null check(length(btrim(body)) between 1 and 2000),
  created_at timestamptz not null default now(),check(sender<>recipient)
);
create index lina_message_pair on public.lina_messages(sender,recipient,created_at desc);
create table public.lina_reports (
  id uuid primary key default gen_random_uuid(),
  reporter uuid not null references public.lina_profiles(user_id) on delete cascade default auth.uid(),
  reported uuid not null references public.lina_profiles(user_id) on delete cascade,
  reason text not null check(length(btrim(reason)) between 1 and 500),
  created_at timestamptz not null default now(),check(reporter<>reported)
);
alter table public.lina_profiles enable row level security;
alter table public.lina_friends enable row level security;
alter table public.lina_blocks enable row level security;
alter table public.lina_messages enable row level security;
alter table public.lina_reports enable row level security;
revoke all on public.lina_profiles,public.lina_friends,public.lina_blocks,public.lina_messages,public.lina_reports from public,anon,authenticated;
grant select on public.lina_profiles to authenticated;
grant insert(username) on public.lina_profiles to authenticated;
grant update(username) on public.lina_profiles to authenticated;
grant select,delete on public.lina_friends to authenticated;
grant insert(recipient),update(status) on public.lina_friends to authenticated;
grant select,delete on public.lina_blocks to authenticated;
grant insert(blocked) on public.lina_blocks to authenticated;
grant select on public.lina_messages to authenticated;
grant insert(recipient,body) on public.lina_messages to authenticated;
grant insert(reported,reason) on public.lina_reports to authenticated;
create policy lina_blocks_participants on public.lina_blocks for select to authenticated using((select auth.uid()) in (blocker,blocked));
create policy lina_blocks_create on public.lina_blocks for insert to authenticated with check(blocker=(select auth.uid()));
create policy lina_blocks_remove on public.lina_blocks for delete to authenticated using(blocker=(select auth.uid()));
create policy lina_friends_read on public.lina_friends for select to authenticated using((select auth.uid()) in (requester,recipient));
create policy lina_friends_request on public.lina_friends for insert to authenticated with check(requester=(select auth.uid()) and status='pending' and not exists(select 1 from public.lina_blocks b where (b.blocker,b.blocked) in ((requester,recipient),(recipient,requester))));
create policy lina_friends_reply on public.lina_friends for update to authenticated using(recipient=(select auth.uid()) and status='pending') with check(recipient=(select auth.uid()) and status in ('accepted','declined') and not exists(select 1 from public.lina_blocks b where (b.blocker,b.blocked) in ((requester,recipient),(recipient,requester))));
create policy lina_friends_remove on public.lina_friends for delete to authenticated using((select auth.uid()) in (requester,recipient));
create policy lina_profiles_read on public.lina_profiles for select to authenticated using(user_id=(select auth.uid()) or exists(select 1 from public.lina_friends f where (f.requester,f.recipient) in ((user_id,(select auth.uid())),((select auth.uid()),user_id))));
create policy lina_profiles_create on public.lina_profiles for insert to authenticated with check(user_id=(select auth.uid()));
create policy lina_profiles_update on public.lina_profiles for update to authenticated using(user_id=(select auth.uid())) with check(user_id=(select auth.uid()));
create policy lina_messages_read on public.lina_messages for select to authenticated using((select auth.uid()) in (sender,recipient));
create policy lina_messages_send on public.lina_messages for insert to authenticated with check(sender=(select auth.uid()) and exists(select 1 from public.lina_friends f where f.status='accepted' and (f.requester,f.recipient) in ((sender,recipient),(recipient,sender))) and not exists(select 1 from public.lina_blocks b where (b.blocker,b.blocked) in ((sender,recipient),(recipient,sender))));
create policy lina_reports_create on public.lina_reports for insert to authenticated with check(reporter=(select auth.uid()));
-- Exact-match discovery only. No emails, phone numbers or directory listing.
-- Privileged implementation is in a non-exposed schema; public wrapper is invoker.
create function lina_private.find_profile(term text) returns table(user_id uuid,username text,lina_id bigint)
language sql stable security definer set search_path='' as $$
  select p.user_id,p.username,p.lina_id from public.lina_profiles p
  where auth.uid() is not null and p.user_id<>auth.uid()
  and (p.username=lower(btrim(term)) or p.lina_id::text=btrim(term))
  and not exists(select 1 from public.lina_blocks b where (b.blocker,b.blocked) in ((auth.uid(),p.user_id),(p.user_id,auth.uid()))) limit 1
$$;
revoke all on function lina_private.find_profile(text) from public,anon;
grant execute on function lina_private.find_profile(text) to authenticated;
create function public.lina_find_profile(term text) returns table(user_id uuid,username text,lina_id bigint)
language sql stable security invoker set search_path='' as $$select * from lina_private.find_profile(term)$$;
revoke all on function public.lina_find_profile(text) from public,anon;
grant execute on function public.lina_find_profile(text) to authenticated;
commit;
