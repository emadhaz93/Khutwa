-- Closed adult room pilot candidate. CI only, not a production migration.
begin;
create table public.learning_rooms (
 id bigint generated always as identity primary key,
 level text not null check(level in ('A1','A2','B1','B2','C1','C2')),
 language text not null check(language in ('de','en','fr')),
 title text not null, prompt text not null,
 enabled boolean not null default false,
 unique(level,language)
);
create table public.learning_room_messages (
 id bigint generated always as identity primary key,
 room_id bigint not null references public.learning_rooms(id) on delete cascade,
 sender uuid not null references public.learner_profiles(user_id) on delete cascade,
 body text not null check(char_length(btrim(body)) between 1 and 500),
 created_at timestamptz not null default now()
);
create index room_messages_page on public.learning_room_messages(room_id,id desc);
create index room_messages_rate on public.learning_room_messages(sender,created_at);
create table public.learning_room_reports (
 reporter uuid not null references auth.users(id) on delete cascade,
 message_id bigint not null references public.learning_room_messages(id) on delete cascade,
 reason text not null check(reason in ('harassment','spam','unsafe_contact','other')),
 created_at timestamptz not null default now(),
 primary key(reporter,message_id)
);
alter table public.learning_rooms enable row level security;
alter table public.learning_room_messages enable row level security;
alter table public.learning_room_reports enable row level security;
revoke all on public.learning_rooms,public.learning_room_messages,public.learning_room_reports from public,anon,authenticated;
grant select,insert,update,delete on public.learning_rooms to service_role;
grant select,delete on public.learning_room_messages,public.learning_room_reports to service_role;
insert into public.learning_rooms(level,language,title,prompt) values
 ('A1','de','التعارف','Wie heißt du? Was lernst du?'),
 ('A2','de','الحياة اليومية','Was machst du am Wochenende?'),
 ('B1','de','تبادل التجارب','Welche Erfahrung hat dich verändert?'),
 ('B2','de','النقاش','Welche Vorteile hat das Lernen in Gruppen?'),
 ('C1','de','وجهات النظر','Wie verändert Technik unseren Alltag?'),
 ('C2','de','الحوار المتقدم','Wie lassen sich unterschiedliche Perspektiven vermitteln?');
-- All rows private. Privileged RPCs check active membership, opt-in, and level.
create function public.room_access(room bigint) returns boolean language sql stable security definer set search_path='' as $$
 select exists(select 1 from public.learning_rooms r
 join public.learner_profiles p on p.user_id=auth.uid() and p.partner_opt_in
 join public.chat_pilot_members m on m.user_id=p.user_id and m.enabled
 where r.id=room and r.enabled and r.level=p.practice_level and r.language=p.practice_language)
$$;
create function public.my_learning_rooms() returns table(room_id bigint,level text,title text,prompt text)
language sql stable security definer set search_path='' as $$
 select r.id,r.level,r.title,r.prompt from public.learning_rooms r where public.room_access(r.id) order by r.id
$$;
create function public.read_learning_room(room bigint,before_id bigint default null)
returns table(message_id bigint,username text,mine boolean,body text,created_at timestamptz)
language plpgsql stable security definer set search_path='' as $$
begin
 if not public.room_access(room) then raise exception 'unavailable'; end if;
 return query select x.id,p.username,x.sender=auth.uid(),x.body,x.created_at
 from public.learning_room_messages x join public.learner_profiles p on p.user_id=x.sender
 join public.chat_pilot_members m on m.user_id=x.sender and m.enabled
 where x.room_id=room and (before_id is null or x.id<before_id)
 and not exists(select 1 from public.learner_blocks b where (b.blocker=auth.uid() and b.blocked=x.sender) or (b.blocked=auth.uid() and b.blocker=x.sender))
 order by x.id desc limit 50;
end $$;
create function public.send_learning_room(room bigint,message_text text) returns bigint
language plpgsql security definer set search_path='' as $$
declare me uuid:=auth.uid(); msg bigint;
begin
 if not public.room_access(room) or message_text is null or char_length(btrim(message_text)) not between 1 and 500 then raise exception 'unavailable'; end if;
 perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended(me::text,81));
 if (select count(*) from public.learning_room_messages where sender=me and created_at>now()-interval '1 minute')>=6
 or (select count(*) from public.learning_room_messages where sender=me and created_at>now()-interval '24 hours')>=100 then raise exception 'rate limit'; end if;
 insert into public.learning_room_messages(room_id,sender,body) values(room,me,btrim(message_text)) returning id into msg;
 return msg;
end $$;
create function public.report_learning_room(room bigint,message bigint,reason_code text) returns void
language plpgsql security definer set search_path='' as $$
declare me uuid:=auth.uid();
begin
 if not public.room_access(room) or reason_code is null or reason_code not in ('harassment','spam','unsafe_contact','other') then raise exception 'unavailable'; end if;
 perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended(me::text,82));
 if (select count(*) from public.learning_room_reports where reporter=me and created_at>now()-interval '24 hours')>=10 then raise exception 'rate limit'; end if;
 if not exists(select 1 from public.read_learning_room(room,null) x where x.message_id=message and not x.mine) then raise exception 'unavailable'; end if;
 insert into public.learning_room_reports(reporter,message_id,reason) values(me,message,reason_code) on conflict do nothing;
end $$;
create function public.block_learning_room_sender(room bigint,message bigint) returns void
language plpgsql security definer set search_path='' as $$
declare me uuid:=auth.uid(); other_user uuid;
begin
 if not public.room_access(room) then raise exception 'unavailable'; end if;
 select x.sender into other_user from public.learning_room_messages x where x.room_id=room and x.id=message and x.sender<>me;
 if other_user is null then raise exception 'unavailable'; end if;
 insert into public.learner_blocks(blocker,blocked) values(me,other_user) on conflict do nothing;
end $$;
revoke all on function public.room_access(bigint),public.my_learning_rooms(),public.read_learning_room(bigint,bigint),public.send_learning_room(bigint,text),public.report_learning_room(bigint,bigint,text),public.block_learning_room_sender(bigint,bigint) from public,anon,authenticated;
grant execute on function public.my_learning_rooms(),public.read_learning_room(bigint,bigint),public.send_learning_room(bigint,text),public.report_learning_room(bigint,bigint,text),public.block_learning_room_sender(bigint,bigint) to authenticated;
commit;
