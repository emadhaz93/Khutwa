-- REVIEW CANDIDATE ONLY. NOT auto-applied by supabase db push.
-- Closed adult pilot; enroll individual verified, consenting testers only after review.
begin;
grant select (user_id,enabled) on public.chat_pilot_members to authenticated;
create policy pilot_membership_self on public.chat_pilot_members for select to authenticated
 using ((select auth.uid())=user_id);
-- Restrictive policy combines with existing ownership policies, never replaces them.
create policy pilot_profile_gate on public.learner_profiles as restrictive for all to authenticated
 using (exists(select 1 from public.chat_pilot_members m where m.user_id=(select auth.uid()) and m.enabled))
 with check (exists(select 1 from public.chat_pilot_members m where m.user_id=(select auth.uid()) and m.enabled));
grant select,insert,update on public.learner_profiles to authenticated;
create or replace function public.request_learner(exact_username text)
returns void language plpgsql security definer set search_path='' as $$
declare me uuid:=auth.uid(); target uuid;
begin
 if not exists(select 1 from public.chat_pilot_members where user_id=me and enabled) or not exists(select 1 from public.learner_profiles where user_id=me and discoverable) then raise exception 'unavailable'; end if;
 if exact_username is null or exact_username !~ '^[a-z][a-z0-9_]{3,23}$' then raise exception 'unavailable'; end if;
 perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended(me::text,0));
 -- Never reveal a missing, blocked, non-discoverable or already requested user.
 if (select count(*) from public.learner_requests where sender=me and created_at>now()-interval '24 hours')>=10 then raise exception 'request limit'; end if;
 select user_id into target from public.learner_profiles where username=exact_username and discoverable and exists(select 1 from public.chat_pilot_members m where m.user_id=learner_profiles.user_id and m.enabled);
 if target is null or target=me then return; end if;
 if exists(select 1 from public.learner_blocks where (blocker=me and blocked=target) or (blocker=target and blocked=me)) then return; end if;
 if exists(select 1 from public.learner_requests where (sender=me and receiver=target) or (sender=target and receiver=me)) then return; end if;
 insert into public.learner_requests(sender,receiver) values(me,target) on conflict do nothing;
end; $$;
create or replace function public.my_learner_requests()
returns table(request_id bigint,username text,incoming boolean,state text)
language sql stable security definer set search_path='' as $$
 select r.id,p.username,r.receiver=auth.uid(),r.state
 from public.learner_requests r
 join public.learner_profiles p on p.user_id=case when r.sender=auth.uid() then r.receiver else r.sender end
 where exists(select 1 from public.chat_pilot_members m where m.user_id=auth.uid() and m.enabled)
 and exists(select 1 from public.chat_pilot_members m where m.user_id=p.user_id and m.enabled) and (r.sender=auth.uid() or r.receiver=auth.uid())
 and not exists(select 1 from public.learner_blocks b where (b.blocker=r.sender and b.blocked=r.receiver) or (b.blocker=r.receiver and b.blocked=r.sender))
 order by r.created_at desc limit 100;
$$;
create or replace function public.answer_learner_request(request_id bigint,accept boolean)
returns void language plpgsql security definer set search_path='' as $$
begin
 update public.learner_requests r set state=case when accept then 'accepted' else 'declined' end
 where exists(select 1 from public.chat_pilot_members m where m.user_id=auth.uid() and m.enabled)
 and exists(select 1 from public.chat_pilot_members m where m.user_id=r.sender and m.enabled)
 and r.id=request_id and r.receiver=auth.uid() and r.state='pending'
 and not exists(select 1 from public.learner_blocks b where (b.blocker=r.sender and b.blocked=r.receiver) or (b.blocker=r.receiver and b.blocked=r.sender));
end; $$;
create or replace function public.my_compatible_partners()
returns table(request_id bigint,username text,practice_level text,practice_language text)
language sql stable security definer set search_path='' as $$
 select r.id,p.username,p.practice_level,p.practice_language
 from public.learner_requests r
 join public.learner_profiles me on me.user_id=auth.uid()
 join public.learner_profiles p on p.user_id=case when r.sender=me.user_id then r.receiver else r.sender end
 where exists(select 1 from public.chat_pilot_members m where m.user_id=me.user_id and m.enabled)
 and exists(select 1 from public.chat_pilot_members m where m.user_id=p.user_id and m.enabled)
 and (r.sender=me.user_id or r.receiver=me.user_id)
 and r.state='accepted'
 and me.partner_opt_in and p.partner_opt_in
 and p.practice_level=me.practice_level and p.practice_language=me.practice_language
 and not exists(select 1 from public.learner_blocks b where
  (b.blocker=me.user_id and b.blocked=p.user_id) or (b.blocker=p.user_id and b.blocked=me.user_id))
 order by r.id desc limit 50;
$$;
create or replace function public.block_learner_request(request_id bigint)
returns void language plpgsql security definer set search_path='' as $$
declare me uuid:=auth.uid(); other_user uuid;
begin
 if not exists(select 1 from public.chat_pilot_members where user_id=me and enabled) then raise exception 'unavailable'; end if;
 select case when r.sender=me then r.receiver else r.sender end into other_user
 from public.learner_requests r where r.id=request_id and (r.sender=me or r.receiver=me);
 if other_user is null then raise exception 'unavailable'; end if;
 insert into public.learner_blocks(blocker,blocked) values(me,other_user) on conflict do nothing;
end; $$;
create or replace function public.report_learner_request(request_id bigint,reason text)
returns void language plpgsql security definer set search_path='' as $$
declare me uuid:=auth.uid(); other_user uuid;
begin
 if not exists(select 1 from public.chat_pilot_members where user_id=me and enabled) or reason is null or reason not in ('harassment','spam','unsafe_contact','other') then raise exception 'unavailable'; end if;
 perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended(me::text,1));
 if (select count(*) from public.learner_reports where reporter=me and created_at>now()-interval '24 hours')>=10 then raise exception 'report limit'; end if;
 select case when r.sender=me then r.receiver else r.sender end into other_user
 from public.learner_requests r where r.id=request_id and (r.sender=me or r.receiver=me);
 if other_user is null then raise exception 'unavailable'; end if;
 insert into public.learner_reports(reporter,reported,request_id,reason) values(me,other_user,request_id,reason);
end; $$;
-- Existing chat procedures already require both approved memberships, mutual opt-in,
-- accepted contact, and no block. Keep table access denied.
revoke execute on function public.request_learner(text),public.my_learner_requests(),public.answer_learner_request(bigint,boolean),public.my_compatible_partners(),public.block_learner_request(bigint),public.report_learner_request(bigint,text),public.can_use_partner_chat(bigint),public.read_partner_messages(bigint,bigint),public.send_partner_message(bigint,text),public.report_partner_message(bigint,bigint,text) from public,anon;
grant execute on function public.request_learner(text),public.my_learner_requests(),public.answer_learner_request(bigint,boolean),public.my_compatible_partners(),public.block_learner_request(bigint),public.report_learner_request(bigint,text),public.can_use_partner_chat(bigint),public.read_partner_messages(bigint,bigint),public.send_partner_message(bigint,text),public.report_partner_message(bigint,bigint,text) to authenticated;
commit;
