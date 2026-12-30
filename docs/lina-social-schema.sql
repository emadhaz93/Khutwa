-- Social feature staging schema. NOT deployed. Apply only to a verified Khutwa
-- development project after owner approval of privacy/moderation and integration tests.
begin;
create schema if not exists lina_private;
revoke all on schema lina_private from public;
grant usage on schema lina_private to authenticated;
-- Server-managed invite list for a closed adult pilot, never writable by clients.
create table lina_private.beta_members (user_id uuid primary key references auth.users(id) on delete cascade);
alter table lina_private.beta_members enable row level security;
revoke all on lina_private.beta_members from public,anon,authenticated;
create function lina_private.is_member() returns boolean language sql stable security definer set search_path='' as $
 select exists(select 1 from lina_private.beta_members b join auth.users u on u.id=b.user_id
   where b.user_id=auth.uid() and u.email_confirmed_at is not null)
$;
revoke all on function lina_private.is_member() from public,anon;
grant execute on function lina_private.is_member() to authenticated;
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
create policy lina_friends_request on public.lina_friends for insert to authenticated with check(requester=(select auth.uid()) and status='pending' and not exists(select 1 from public.lina_blocks b where (b.blocker,b.blocked) in ((lina_friends.requester,lina_friends.recipient),(lina_friends.recipient,lina_friends.requester))));
create policy lina_friends_reply on public.lina_friends for update to authenticated using(recipient=(select auth.uid()) and status='pending') with check(recipient=(select auth.uid()) and status in ('accepted','declined') and not exists(select 1 from public.lina_blocks b where (b.blocker,b.blocked) in ((lina_friends.requester,lina_friends.recipient),(lina_friends.recipient,lina_friends.requester))));
create policy lina_friends_remove on public.lina_friends for delete to authenticated using((select auth.uid()) in (requester,recipient));
create policy lina_profiles_read on public.lina_profiles for select to authenticated using(user_id=(select auth.uid()) or exists(select 1 from public.lina_friends f where (f.requester,f.recipient) in ((user_id,(select auth.uid())),((select auth.uid()),user_id))));
create policy lina_profiles_create on public.lina_profiles for insert to authenticated with check(user_id=(select auth.uid()));
create policy lina_profiles_update on public.lina_profiles for update to authenticated using(user_id=(select auth.uid())) with check(user_id=(select auth.uid()));
create policy lina_messages_read on public.lina_messages for select to authenticated using((select auth.uid()) in (sender,recipient));
create policy lina_messages_send on public.lina_messages for insert to authenticated with check(sender=(select auth.uid()) and exists(select 1 from public.lina_friends f where f.status='accepted' and (f.requester,f.recipient) in ((lina_messages.sender,lina_messages.recipient),(lina_messages.recipient,lina_messages.sender))) and not exists(select 1 from public.lina_blocks b where (b.blocker,b.blocked) in ((lina_messages.sender,lina_messages.recipient),(lina_messages.recipient,lina_messages.sender))));
create policy lina_reports_create on public.lina_reports for insert to authenticated with check(reporter=(select auth.uid()));
-- Restrictive member checks apply in addition to every permissive policy.
create policy lina_profiles_pilot on public.lina_profiles as restrictive for all to authenticated using(lina_private.is_member()) with check(lina_private.is_member());
create policy lina_friends_pilot on public.lina_friends as restrictive for all to authenticated using(lina_private.is_member()) with check(lina_private.is_member());
create policy lina_blocks_pilot on public.lina_blocks as restrictive for all to authenticated using(lina_private.is_member()) with check(lina_private.is_member());
create policy lina_messages_pilot on public.lina_messages as restrictive for all to authenticated using(lina_private.is_member()) with check(lina_private.is_member());
create policy lina_reports_pilot on public.lina_reports as restrictive for all to authenticated using(lina_private.is_member()) with check(lina_private.is_member());
-- Exact-match discovery only. No emails, phone numbers or directory listing.
-- Privileged implementation is in a non-exposed schema; public wrapper is invoker.
create table lina_private.rate_windows (user_id uuid references auth.users(id) on delete cascade, action text, bucket timestamptz, hits integer not null default 0, primary key(user_id,action,bucket));
alter table lina_private.rate_windows enable row level security;
revoke all on lina_private.rate_windows from public,anon,authenticated;
create function lina_private.consume_limit(action_name text, max_hits integer) returns void
language plpgsql security definer set search_path='' as $
declare n integer;
begin
  if not lina_private.is_member() then raise exception 'Membership required'; end if;
  insert into lina_private.rate_windows(user_id,action,bucket,hits)
  values(auth.uid(),action_name,date_trunc('hour',now()),1)
  on conflict(user_id,action,bucket) do update set hits=lina_private.rate_windows.hits+1 returning hits into n;
  if n>max_hits then raise exception 'Rate limit reached'; end if;
end $;
revoke all on function lina_private.consume_limit(text,integer) from public,anon,authenticated;
create function lina_private.limit_write() returns trigger language plpgsql security definer set search_path='' as $
begin
  perform lina_private.consume_limit(tg_table_name,case tg_table_name when 'lina_messages' then 120 when 'lina_friends' then 15 else 10 end);
  return new;
end $;
revoke all on function lina_private.limit_write() from public,anon,authenticated;
create trigger lina_friend_limit before insert on public.lina_friends for each row execute function lina_private.limit_write();
create trigger lina_message_limit before insert on public.lina_messages for each row execute function lina_private.limit_write();
create trigger lina_report_limit before insert on public.lina_reports for each row execute function lina_private.limit_write();
create function lina_private.find_profile(term text) returns table(user_id uuid,username text,lina_id bigint)
language plpgsql volatile security definer set search_path='' as $
begin
  perform lina_private.consume_limit('lookup',30);
  return query select p.user_id,p.username,p.lina_id from public.lina_profiles p
  where lina_private.is_member() and p.user_id<>auth.uid()
  and exists(select 1 from lina_private.beta_members b join auth.users u on u.id=b.user_id where b.user_id=p.user_id and u.email_confirmed_at is not null)
  and (p.username=lower(btrim(term)) or p.lina_id::text=btrim(term))
  and not exists(select 1 from public.lina_blocks b where (b.blocker,b.blocked) in ((auth.uid(),p.user_id),(p.user_id,auth.uid()))) limit 1;
end $;
revoke all on function lina_private.find_profile(text) from public,anon;
grant execute on function lina_private.find_profile(text) to authenticated;
create function public.lina_find_profile(term text) returns table(user_id uuid,username text,lina_id bigint)
language sql volatile security invoker set search_path='' as $select * from lina_private.find_profile(term)$;
revoke all on function public.lina_find_profile(text) from public,anon;
grant execute on function public.lina_find_profile(text) to authenticated;
commit;
