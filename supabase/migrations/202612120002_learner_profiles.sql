-- Staging-only community foundation. No chat, media or public directory.
begin;
create table public.learner_profiles (
 user_id uuid primary key references auth.users(id) on delete cascade,
 username text not null unique check (username ~ '^[a-z][a-z0-9_]{3,23}$'),
 discoverable boolean not null default false,
 created_at timestamptz not null default now()
);
alter table public.learner_profiles enable row level security;
revoke all on public.learner_profiles from public,anon,authenticated;
grant select,insert,update,delete on public.learner_profiles to authenticated;
create policy own_profile_read on public.learner_profiles for select to authenticated using (auth.uid()=user_id);
create policy own_profile_insert on public.learner_profiles for insert to authenticated with check(auth.uid()=user_id);
create policy own_profile_update on public.learner_profiles for update to authenticated using(auth.uid()=user_id) with check(auth.uid()=user_id);
create policy own_profile_delete on public.learner_profiles for delete to authenticated using(auth.uid()=user_id);

-- Private, mutually confirmed connection requests. No public listing or messages.
create table public.learner_blocks (
 blocker uuid references auth.users(id) on delete cascade,
 blocked uuid references auth.users(id) on delete cascade,
 primary key(blocker,blocked), check(blocker<>blocked)
);
alter table public.learner_blocks enable row level security;
revoke all on public.learner_blocks from public,anon,authenticated;
grant select,insert,delete on public.learner_blocks to authenticated;
create policy own_blocks_read on public.learner_blocks for select to authenticated using(auth.uid()=blocker);
create policy own_blocks_insert on public.learner_blocks for insert to authenticated with check(auth.uid()=blocker);
create policy own_blocks_delete on public.learner_blocks for delete to authenticated using(auth.uid()=blocker);

-- Requests are created only through the exact-handle RPC; no client may
-- change sender, receiver or status directly. Keep rows private.
create table public.learner_requests (
 id bigint generated always as identity primary key,
 sender uuid not null references public.learner_profiles(user_id) on delete cascade,
 receiver uuid not null references public.learner_profiles(user_id) on delete cascade,
 state text not null default 'pending' check(state in ('pending','accepted','declined')),
 created_at timestamptz not null default now(),
 check(sender<>receiver),
 unique(sender,receiver)
);
alter table public.learner_requests enable row level security;
revoke all on public.learner_requests from public,anon,authenticated;
-- All client access through scoped RPCs.
create function public.request_learner(exact_username text)
returns void language plpgsql security definer set search_path='' as $$
declare me uuid:=auth.uid(); target uuid;
begin
 if me is null or not exists(select 1 from public.learner_profiles where user_id=me and discoverable) then raise exception 'unavailable'; end if;
 if exact_username is null or exact_username !~ '^[a-z][a-z0-9_]{3,23}$' then raise exception 'unavailable'; end if;
 perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended(me::text,0));
 -- Never reveal a missing, blocked, non-discoverable or already requested user.
 if (select count(*) from public.learner_requests where sender=me and created_at>now()-interval '24 hours')>=10 then raise exception 'request limit'; end if;
 select user_id into target from public.learner_profiles where username=exact_username and discoverable;
 if target is null or target=me then return; end if;
 if exists(select 1 from public.learner_blocks where (blocker=me and blocked=target) or (blocker=target and blocked=me)) then return; end if;
 if exists(select 1 from public.learner_requests where (sender=me and receiver=target) or (sender=target and receiver=me)) then return; end if;
 insert into public.learner_requests(sender,receiver) values(me,target) on conflict do nothing;
end; $$;
revoke all on function public.request_learner(text) from public,anon;
grant execute on function public.request_learner(text) to authenticated;

create function public.my_learner_requests()
returns table(request_id bigint,username text,incoming boolean,state text)
language sql stable security definer set search_path='' as $$
 select r.id,p.username,r.receiver=auth.uid(),r.state
 from public.learner_requests r
 join public.learner_profiles p on p.user_id=case when r.sender=auth.uid() then r.receiver else r.sender end
 where auth.uid() is not null and (r.sender=auth.uid() or r.receiver=auth.uid())
 and not exists(select 1 from public.learner_blocks b where (b.blocker=r.sender and b.blocked=r.receiver) or (b.blocker=r.receiver and b.blocked=r.sender))
 order by r.created_at desc limit 100;
$$;
revoke all on function public.my_learner_requests() from public,anon;
grant execute on function public.my_learner_requests() to authenticated;
create function public.answer_learner_request(request_id bigint,accept boolean)
returns void language plpgsql security definer set search_path='' as $$
begin
 update public.learner_requests r set state=case when accept then 'accepted' else 'declined' end
 where r.id=request_id and r.receiver=auth.uid() and r.state='pending'
 and not exists(select 1 from public.learner_blocks b where (b.blocker=r.sender and b.blocked=r.receiver) or (b.blocker=r.receiver and b.blocked=r.sender));
end; $$;
revoke all on function public.answer_learner_request(bigint,boolean) from public,anon;
grant execute on function public.answer_learner_request(bigint,boolean) to authenticated;
commit;
