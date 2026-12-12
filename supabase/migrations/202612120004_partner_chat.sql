-- Closed adult staging pilot only. No general public chat or automatic enrollment.
begin;
create table public.chat_pilot_members (
 user_id uuid primary key references auth.users(id) on delete cascade,
 enabled boolean not null default false
);
alter table public.chat_pilot_members enable row level security;
revoke all on public.chat_pilot_members from public,anon,authenticated;
grant select,insert,update,delete on public.chat_pilot_members to service_role;

create table public.partner_messages (
 id bigint generated always as identity primary key,
 request_id bigint not null references public.learner_requests(id) on delete cascade,
 sender uuid not null references auth.users(id) on delete cascade,
 body text not null check(char_length(btrim(body)) between 1 and 1000),
 created_at timestamptz not null default now()
);
create index partner_messages_thread on public.partner_messages(request_id,id desc);
create index partner_messages_sender on public.partner_messages(sender,created_at);
alter table public.partner_messages enable row level security;
revoke all on public.partner_messages from public,anon,authenticated;
grant select,delete on public.partner_messages to service_role;

-- All read/write access checks accepted contact, both allowlisted pilot
-- members, mutual opt-in, and blocks in either direction.
create function public.can_use_partner_chat(thread_id bigint)
returns boolean language sql stable security definer set search_path='' as $$
 select exists(
  select 1 from public.learner_requests r
  join public.chat_pilot_members a on a.user_id=r.sender and a.enabled
  join public.chat_pilot_members b on b.user_id=r.receiver and b.enabled
  join public.learner_profiles pa on pa.user_id=r.sender and pa.partner_opt_in
  join public.learner_profiles pb on pb.user_id=r.receiver and pb.partner_opt_in
  where r.id=thread_id and r.state='accepted'
  and auth.uid() in (r.sender,r.receiver)
  and not exists(select 1 from public.learner_blocks k
    where (k.blocker=r.sender and k.blocked=r.receiver) or (k.blocker=r.receiver and k.blocked=r.sender))
 );
$$;
revoke all on function public.can_use_partner_chat(bigint) from public,anon;
grant execute on function public.can_use_partner_chat(bigint) to authenticated;

create function public.read_partner_messages(thread_id bigint,before_id bigint default null)
returns table(message_id bigint,mine boolean,body text,created_at timestamptz)
language plpgsql stable security definer set search_path='' as $$
begin
 if not public.can_use_partner_chat(thread_id) then raise exception 'unavailable'; end if;
 return query select m.id,m.sender=auth.uid(),m.body,m.created_at
 from public.partner_messages m
 where m.request_id=thread_id and (before_id is null or m.id<before_id)
 order by m.id desc limit 50;
end; $$;
revoke all on function public.read_partner_messages(bigint,bigint) from public,anon;
grant execute on function public.read_partner_messages(bigint,bigint) to authenticated;

create function public.send_partner_message(thread_id bigint,message_text text)
returns bigint language plpgsql security definer set search_path='' as $$
declare me uuid:=auth.uid(); new_id bigint;
begin
 if me is null or message_text is null or char_length(btrim(message_text)) not between 1 and 1000 then raise exception 'unavailable'; end if;
 -- Serialize each sender's rate limit.
 perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended(me::text,42));
 if not public.can_use_partner_chat(thread_id) then raise exception 'unavailable'; end if;
 if (select count(*) from public.partner_messages where sender=me and created_at>now()-interval '1 minute')>=12 then raise exception 'rate limit'; end if;
 if (select count(*) from public.partner_messages where sender=me and created_at>now()-interval '24 hours')>=200 then raise exception 'rate limit'; end if;
 insert into public.partner_messages(request_id,sender,body) values(thread_id,me,btrim(message_text)) returning id into new_id;
 return new_id;
end; $$;
revoke all on function public.send_partner_message(bigint,text) from public,anon;
grant execute on function public.send_partner_message(bigint,text) to authenticated;

-- Report a particular received message. Restricted staff evidence; not a
-- public feed. Account deletion cascades reports; retention job is required.
create table public.partner_message_reports (
 id bigint generated always as identity primary key,
 reporter uuid not null references auth.users(id) on delete cascade,
 reported uuid not null references auth.users(id) on delete cascade,
 message_id bigint references public.partner_messages(id) on delete set null,
 evidence text not null check(char_length(evidence)<=1000),
 reason text not null check(reason in ('harassment','spam','unsafe_contact','other')),
 created_at timestamptz not null default now(),
 unique(reporter,message_id)
);
alter table public.partner_message_reports enable row level security;
revoke all on public.partner_message_reports from public,anon,authenticated;
grant select,delete on public.partner_message_reports to service_role;
create function public.report_partner_message(thread_id bigint,reported_message_id bigint,reason_code text)
returns void language plpgsql security definer set search_path='' as $$
declare me uuid:=auth.uid(); found_message public.partner_messages%rowtype;
begin
 if me is null or reason_code is null or reason_code not in ('harassment','spam','unsafe_contact','other') then raise exception 'unavailable'; end if;
 perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended(me::text,43));
 if (select count(*) from public.partner_message_reports where reporter=me and created_at>now()-interval '24 hours')>=10 then raise exception 'report limit'; end if;
 if not public.can_use_partner_chat(thread_id) then raise exception 'unavailable'; end if;
 select * into found_message from public.partner_messages where id=reported_message_id and request_id=thread_id and sender<>me;
 if found_message.id is null then raise exception 'unavailable'; end if;
 insert into public.partner_message_reports(reporter,reported,message_id,evidence,reason)
 values(me,found_message.sender,found_message.id,found_message.body,reason_code) on conflict do nothing;
end; $$;
revoke all on function public.report_partner_message(bigint,bigint,text) from public,anon;
grant execute on function public.report_partner_message(bigint,bigint,text) to authenticated;
commit;
