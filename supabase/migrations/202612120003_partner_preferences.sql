-- Private partner matching foundation. Deploy only to a reviewed adult pilot.
-- No public directory or automated stranger matching. Existing contacts only.
begin;
alter table public.learner_profiles
 add column practice_level text check(practice_level in ('A1','A2','B1','B2','C1','C2')),
 add column practice_language text check(practice_language in ('de','en','fr')),
 add column partner_opt_in boolean not null default false;

create function public.my_compatible_partners()
returns table(request_id bigint,username text,practice_level text,practice_language text)
language sql stable security definer set search_path='' as $$
 select r.id,p.username,p.practice_level,p.practice_language
 from public.learner_requests r
 join public.learner_profiles me on me.user_id=auth.uid()
 join public.learner_profiles p on p.user_id=case when r.sender=me.user_id then r.receiver else r.sender end
 where (r.sender=me.user_id or r.receiver=me.user_id)
 and r.state='accepted'
 and me.partner_opt_in and p.partner_opt_in
 and p.practice_level=me.practice_level and p.practice_language=me.practice_language
 and not exists(select 1 from public.learner_blocks b where
  (b.blocker=me.user_id and b.blocked=p.user_id) or (b.blocker=p.user_id and b.blocked=me.user_id))
 order by r.id desc limit 50;
$$;
revoke all on function public.my_compatible_partners() from public,anon;
grant execute on function public.my_compatible_partners() to authenticated;

-- Blocking by a request already visible to the caller, without exposing user IDs.
create function public.block_learner_request(request_id bigint)
returns void language plpgsql security definer set search_path='' as $$
declare me uuid:=auth.uid(); other_user uuid;
begin
 if me is null then raise exception 'unavailable'; end if;
 select case when r.sender=me then r.receiver else r.sender end into other_user
 from public.learner_requests r where r.id=request_id and (r.sender=me or r.receiver=me);
 if other_user is null then raise exception 'unavailable'; end if;
 insert into public.learner_blocks(blocker,blocked) values(me,other_user) on conflict do nothing;
end; $$;
revoke all on function public.block_learner_request(bigint) from public,anon;
grant execute on function public.block_learner_request(bigint) to authenticated;

-- Reports are private to moderation staff with service access; no client reads.
create table public.learner_reports (
 id bigint generated always as identity primary key,
 reporter uuid not null references auth.users(id) on delete cascade,
 reported uuid not null references auth.users(id) on delete cascade,
 request_id bigint references public.learner_requests(id) on delete set null,
 reason text not null check(reason in ('harassment','spam','unsafe_contact','other')),
 created_at timestamptz not null default now(),
 check(reporter<>reported)
);
alter table public.learner_reports enable row level security;
revoke all on public.learner_reports from public,anon,authenticated;
create function public.report_learner_request(request_id bigint,reason text)
returns void language plpgsql security definer set search_path='' as $$
declare me uuid:=auth.uid(); other_user uuid;
begin
 if me is null or reason is null or reason not in ('harassment','spam','unsafe_contact','other') then raise exception 'unavailable'; end if;
 perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended(me::text,1));
 if (select count(*) from public.learner_reports where reporter=me and created_at>now()-interval '24 hours')>=10 then raise exception 'report limit'; end if;
 select case when r.sender=me then r.receiver else r.sender end into other_user
 from public.learner_requests r where r.id=request_id and (r.sender=me or r.receiver=me);
 if other_user is null then raise exception 'unavailable'; end if;
 insert into public.learner_reports(reporter,reported,request_id,reason) values(me,other_user,request_id,reason);
end; $$;
revoke all on function public.report_learner_request(bigint,text) from public,anon;
grant execute on function public.report_learner_request(bigint,text) to authenticated;
commit;
